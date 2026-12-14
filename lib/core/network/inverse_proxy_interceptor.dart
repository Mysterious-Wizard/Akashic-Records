import 'package:dio/dio.dart';
import '../models/ingest_payloads.dart';
import 'edge_fetcher.dart';
import 'exceptions.dart';

bool isCatalogTimeout(DioException error) =>
    error.response?.statusCode == 522 ||
    error.response?.statusCode == 504 ||
    error.type == DioExceptionType.connectionTimeout ||
    error.type == DioExceptionType.receiveTimeout;

// A separate public catalog. Never send backend session headers or cookies.
Future<String> fetchPhoenixSearch(String query, {Dio? client}) async {
  final http = client ??
      Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 12),
      ));
  try {
    final response = await http.get<String>(
      'https://novelphoenix.com/search',
      queryParameters: {'keyword': query},
      options:
          Options(responseType: ResponseType.plain, followRedirects: false),
    );
    final html = response.data ?? '';
    if (response.statusCode != 200 || html.trim().isEmpty) {
      throw const ScrapingUnavailableException('Phoenix search unavailable');
    }
    return html;
  } finally {
    if (client == null) http.close();
  }
}

bool isPhoenixPage(String path, Uri uri) {
  if (uri.scheme != 'https' ||
      !uri.hasAuthority ||
      uri.origin != 'https://novelphoenix.com' ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment) {
    return false;
  }
  return switch (path) {
    '/api/chapters' => RegExp(r'^/novel/[\w-]+/?$').hasMatch(uri.path),
    '/api/read' =>
      RegExp(r'^/novel/[\w-]+/chapter-[\w.-]+/?$').hasMatch(uri.path),
    _ => false,
  };
}

Future<String> loadPhoenixPage(Uri uri,
    {required bool directory, Dio? client}) async {
  final http = client ??
      Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 15),
      ));
  try {
    final url = directory
        ? '${uri.path.replaceFirst(RegExp(r'/$'), '')}/chapters'
        : uri.path;
    Future<String> page(int n) async {
      final response = await http.getUri<String>(
        Uri.https('novelphoenix.com', url, n == 1 ? null : {'page': '$n'}),
        options:
            Options(responseType: ResponseType.plain, followRedirects: false),
      );
      final html = response.data ?? '';
      if (response.statusCode != 200 ||
          html.isEmpty ||
          (directory && !html.contains('/chapter-'))) {
        throw const ScrapingUnavailableException('Missing Phoenix page');
      }
      return html;
    }

    final first = await page(1);
    if (!directory) return first;
    int last = 1;
    final pattern = RegExp(RegExp.escape(url) + r'\?page=(\d+)');
    for (final link in pattern.allMatches(first)) {
      final n = int.tryParse(link[1]!) ?? 1;
      if (n > last) last = n;
    }
    if (last > 100) {
      throw const ScrapingUnavailableException('Invalid Phoenix pagination');
    }
    final pages = [first];
    for (int i = 2; i <= last; i += 2) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      pages.addAll(await Future.wait([page(i), if (i < last) page(i + 1)]));
    }
    return pages.join('\n');
  } finally {
    if (client == null) http.close();
  }
}

class InverseProxyInterceptor extends Interceptor {
  final EdgeFetcher _edgeFetcher;
  final Dio Function() _ingestDioProvider;
  final _inFlight = <(String, String, String, String), Future<Response>>{};

  InverseProxyInterceptor({
    required EdgeFetcher edgeFetcher,
    required Dio Function() ingestDioProvider,
  })  : _edgeFetcher = edgeFetcher,
        _ingestDioProvider = ingestDioProvider;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final response = err.response;
    final request = err.requestOptions;
    final page = Uri.tryParse(request.queryParameters['url']?.toString() ?? '');
    final phoenix = response?.statusCode == 502 &&
        request.queryParameters['source'] == 'novelfire' &&
        page != null &&
        isPhoenixPage(request.path, page);
    if (response == null || (!phoenix && response.statusCode != 503)) {
      return handler.next(err);
    }

    // Check header or body signal for client proxy requirement
    final hasProxyHeader =
        response.headers.value('x-needs-client-proxy')?.toLowerCase() == 'true';

    final body = response.data is Map<String, dynamic>
        ? response.data as Map<String, dynamic>
        : (response.data is Map
            ? Map<String, dynamic>.from(response.data as Map)
            : null);

    final needsProxy = hasProxyHeader || (body?['needs_client_proxy'] == true);
    if (!phoenix && !needsProxy) {
      return handler.next(err);
    }

    // Extract target novel/chapter URL
    final targetUrl = phoenix
        ? page.toString()
        : (body?['url'] as String?) ??
            (err.requestOptions.queryParameters['url'] as String?);

    if (targetUrl == null || targetUrl.isEmpty) {
      return handler.next(err);
    }

    final options = err.requestOptions;
    if (!const {'/api/read', '/api/chapters', '/api/search'}
        .contains(options.path)) {
      return handler.next(err);
    }
    final key = (
      options.path,
      targetUrl,
      (body?['source'] ?? options.queryParameters['source']).toString(),
      (body?['query'] ?? options.queryParameters['q']).toString()
    );
    try {
      final result = await _inFlight.putIfAbsent(
          key,
          () => _resolve(options, targetUrl, phoenix ? null : body, phoenix)
                  .whenComplete(() {
                _inFlight.remove(key);
              }));
      handler.resolve(result);
    } catch (error) {
      if (error is DioException && error.response?.statusCode == 429) {
        return handler.reject(error);
      }
      final ingestion = error is DioException &&
          error.requestOptions.path.startsWith('/api/ingest/');
      final stage =
          ingestion ? 'directory or result processing' : 'provider fetch';
      final reason = error is DioException
          ? error.response?.statusCode?.toString() ?? error.type.name
          : error.runtimeType.toString();
      final host = error is DioException && !ingestion
          ? error.requestOptions.uri.host
          : Uri.tryParse(targetUrl)?.host ?? 'provider';
      handler.reject(DioException(
        requestOptions: options,
        error: ScrapingUnavailableException(
            'Could not load the provider page. ($host, $stage, $reason)',
            error),
      ));
    }
  }

  Future<Response> _resolve(RequestOptions options, String targetUrl,
      Map<String, dynamic>? body, bool phoenix) async {
    String rawHtml;
    try {
      rawHtml = phoenix
          ? await loadPhoenixPage(Uri.parse(targetUrl),
              directory: options.path == '/api/chapters')
          : await _edgeFetcher.fetchHtml(targetUrl);
    } on DioException catch (error) {
      final query = options.queryParameters['q'];
      if (options.path != '/api/search' ||
          options.queryParameters['source'] != 'novelfire' ||
          Uri.tryParse(targetUrl)?.host != 'novelfire.net' ||
          query is! String ||
          query.trim().isEmpty ||
          !isCatalogTimeout(error)) {
        rethrow;
      }
      rawHtml = await fetchPhoenixSearch(query);
    }

    // 2. Select appropriate ingestion endpoint
    final requestPath = options.path;
    final queryParams = options.queryParameters;
    final sourceId = (body?['source'] as String?) ??
        (queryParams['source'] as String?) ??
        '';
    final ingestDio = _ingestDioProvider();

    Response ingestResponse;

    if (requestPath.contains('/api/search')) {
      final query =
          (body?['query'] as String?) ?? (queryParams['q'] as String?) ?? '';
      final payload = IngestSearchRequest(
        sourceId: sourceId,
        query: query,
        rawHtml: rawHtml,
      );

      ingestResponse = await ingestDio.post(
        '/api/ingest/search',
        data: payload.toJson(),
      );
    } else if (requestPath.contains('/api/chapters')) {
      final payload = IngestChapterListRequest(
        sourceId: sourceId,
        novelUrl: targetUrl,
        rawHtml: rawHtml,
        title: queryParams['title'] as String?,
      );

      ingestResponse = await ingestDio.post(
        '/api/ingest/chapters',
        data: payload.toJson(),
      );
    } else {
      final payload = IngestChapterRequest(
        sourceId: sourceId,
        chapterUrl: targetUrl,
        rawHtml: rawHtml,
        novelTitle: (queryParams['novel_title'] as String?) ?? '',
      );

      ingestResponse = await ingestDio.post(
        '/api/ingest/chapter',
        data: payload.toJson(),
      );
    }

    return ingestResponse;
  }
}
