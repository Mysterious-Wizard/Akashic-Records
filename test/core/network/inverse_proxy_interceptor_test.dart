import 'dart:async';
import 'package:web_reader_client/core/network/inverse_proxy_interceptor.dart';
import 'package:web_reader_client/core/network/device_session.dart';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_reader_client/core/network/api_client.dart';
import 'package:web_reader_client/core/network/edge_fetcher.dart';
import 'package:web_reader_client/core/network/exceptions.dart';

class TestSession extends DeviceSession {
  TestSession() : super('https://test-backend');
  @override
  Future<void> authorize(RequestOptions options) async {}
}

class StubEdgeFetcher implements EdgeFetcher {
  String htmlToReturn =
      '<html><body><p>Edge fetched novel chapter text</p></body></html>';
  int fetchCount = 0;
  Completer<void>? gate;
  bool shouldThrow = false;

  @override
  Future<String> fetchHtml(String url) async {
    fetchCount++;
    await gate?.future;
    if (shouldThrow) {
      throw const ScrapingUnavailableException('Simulated edge fetch failure');
    }
    return htmlToReturn;
  }
}

void main() {
  test('Phoenix fallback is limited to canonical book and chapter paths', () {
    const book = 'https://novelphoenix.com/novel/hero-of-darkness';
    expect(isPhoenixPage('/api/chapters', Uri.parse(book)), isTrue);
    expect(isPhoenixPage('/api/read', Uri.parse('$book/chapter-48')), isTrue);
    for (final bad in [
      'http://novelphoenix.com/novel/book',
      'https://other.com/novel/book',
      '$book?url=other',
      '/relative',
      '$book/chapters',
      'https://novelphoenix.com:8001/novel/book'
    ]) {
      expect(isPhoenixPage('/api/chapters', Uri.parse(bad)), isFalse);
    }
  });
  test('Phoenix public directory loads all 14 pages exactly once', () async {
    final pages = <int>[];
    final http = Dio()
      ..httpClientAdapter = _MockAdapter((options) async {
        expect(options.uri.host, 'novelphoenix.com');
        expect(options.followRedirects, isFalse);
        final page = int.parse(options.uri.queryParameters['page'] ?? '1');
        pages.add(page);
        return ResponseBody.fromString(
            '<a href="/novel/book/chapters?page=14">last</a><a href="/novel/book/chapter-$page">item</a>',
            200);
      });
    final result = await loadPhoenixPage(
        Uri.parse('https://novelphoenix.com/novel/book'),
        directory: true,
        client: http);
    expect(result, contains('/chapter-14'));
    expect(pages, unorderedEquals(List.generate(14, (i) => i + 1)));
  });

  test('NovelFire origin timeout is distinct from access and quota errors', () {
    final request = RequestOptions(path: '/search');
    for (final status in [403, 429, 503, 504, 522]) {
      final error = DioException(
          requestOptions: request,
          response: Response(requestOptions: request, statusCode: status));
      expect(isCatalogTimeout(error), [504, 522].contains(status));
    }
  });

  test('Phoenix uses public search with only the encoded query', () async {
    final http = Dio()
      ..httpClientAdapter = _MockAdapter((options) async {
        expect(options.uri.host, 'novelphoenix.com');
        expect(options.uri.path, '/search');
        expect(options.uri.queryParameters, {'keyword': 'Hero & Darkness'});
        expect(options.followRedirects, isFalse);
        expect(
            options.headers.keys.where((k) =>
                k.startsWith('X-') || k.toLowerCase() == 'authorization'),
            isEmpty);
        return ResponseBody.fromString('<html>results</html>', 200);
      });
    expect(await fetchPhoenixSearch('Hero & Darkness', client: http),
        '<html>results</html>');
  });

  group('InverseProxyInterceptor Automated Proxy Resolution Tests', () {
    late StubEdgeFetcher edgeFetcher;
    late Dio mainDio;
    late Dio ingestDio;
    late List<Map<String, dynamic>> ingestRequests;

    setUp(() {
      edgeFetcher = StubEdgeFetcher();
      ingestRequests = [];

      ingestDio = Dio(BaseOptions(baseUrl: 'http://test-backend:8000'));
      ingestDio.httpClientAdapter = _MockAdapter((options) async {
        if (options.path == '/api/ingest/chapter') {
          final data = options.data is Map
              ? options.data as Map<String, dynamic>
              : jsonDecode(options.data as String) as Map<String, dynamic>;
          ingestRequests.add(data);

          // Return sanitized StandardizedChapter JSON
          final responsePayload = {
            'title': 'Chapter 1: Awaken',
            'chapter_number': 1.0,
            'paragraphs': [
              'Sanitized paragraph 1 from backend after ingestion.',
              'Sanitized paragraph 2 from backend.',
            ],
            'prev_chapter_url': null,
            'next_chapter_url': 'https://source.com/ch2',
            'source_id': data['source_id'],
            'from_cache': false,
            'elapsed_ms': 5.2,
          };

          return ResponseBody.fromString(
            jsonEncode(responsePayload),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        } else if (options.path == '/api/ingest/chapters') {
          final data = options.data is Map
              ? options.data as Map<String, dynamic>
              : jsonDecode(options.data as String) as Map<String, dynamic>;
          ingestRequests.add(data);

          final responsePayload = {
            'source_id': data['source_id'],
            'novel_url': data['novel_url'],
            'total': 1,
            'chapters': [
              {
                'id': 'ch-1',
                'title': 'Chapter 1: Awaken',
                'url': 'https://source.com/ch1',
                'chapter_number': 1.0,
              }
            ],
            'from_cache': false,
            'elapsed_ms': 6.1,
          };

          return ResponseBody.fromString(
            jsonEncode(responsePayload),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        } else if (options.path == '/api/ingest/search') {
          final data = options.data is Map
              ? options.data as Map<String, dynamic>
              : jsonDecode(options.data as String) as Map<String, dynamic>;
          ingestRequests.add(data);

          final responsePayload = {
            'query': data['query'],
            'total': 1,
            'results': [
              {
                'id': 'novel-1',
                'title': 'Lord of the Mysteries',
                'url': 'https://novelfire.net/book/lord-of-the-mysteries',
                'cover_url': 'https://novelfire.net/cover.jpg',
                'source_id': data['source_id'],
                'latest_chapter': 'Chapter 1432',
              }
            ],
            'from_cache': false,
            'elapsed_ms': 12.4,
          };

          return ResponseBody.fromString(
            jsonEncode(responsePayload),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }

        return ResponseBody.fromString('Not Found', 404);
      });

      mainDio = createDioClient(
        session: TestSession(),
        baseUrl: 'http://test-backend:8000',
        edgeFetcher: edgeFetcher,
        ingestDio: ingestDio,
        enableLogging: false,
      );
    });

    test('Regular 200 response passes through without interceptor trigger',
        () async {
      mainDio.httpClientAdapter = _MockAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({'title': 'Direct Read'}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final response = await mainDio.get(
        '/api/read',
        queryParameters: {
          'source': 'novelfire',
          'url': 'https://source.com/ch1'
        },
      );

      expect(response.statusCode, equals(200));
      expect(response.data['title'], equals('Direct Read'));
      expect(edgeFetcher.fetchCount, equals(0));
      expect(ingestRequests.isEmpty, isTrue);
    });

    test('Non-503 errors (e.g. 404) pass through normally', () async {
      mainDio.httpClientAdapter = _MockAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({'detail': 'Not found'}),
          404,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      expect(
        () => mainDio.get(
          '/api/read',
          queryParameters: {
            'source': 'novelfire',
            'url': 'https://source.com/ch1'
          },
        ),
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'status', 404),
        ),
      );

      expect(edgeFetcher.fetchCount, equals(0));
    });

    test(
        '503 error with X-Needs-Client-Proxy: true is intercepted, fetched at edge, ingested, and resolved to 200 OK',
        () async {
      mainDio.httpClientAdapter = _MockAdapter((options) async {
        // Backend returns 503 + X-Needs-Client-Proxy signal
        return ResponseBody.fromString(
          jsonEncode({
            'detail': 'Cloudflare challenge detected on https://source.com/ch1',
            'needs_client_proxy': true,
            'url': 'https://source.com/ch1',
          }),
          503,
          headers: {
            'x-needs-client-proxy': ['true'],
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final response = await mainDio.get(
        '/api/read',
        queryParameters: {
          'source': 'novelfire',
          'url': 'https://source.com/ch1',
          'novel_title': 'Solo Leveling',
        },
      );

      // Verify the calling code receives 200 OK seamlessly
      expect(response.statusCode, equals(200));
      expect(response.data['title'], equals('Chapter 1: Awaken'));
      expect(response.data['paragraphs'], isA<List>());
      expect(
        (response.data['paragraphs'] as List).first,
        contains('Sanitized paragraph 1'),
      );

      // Verify edge fetcher was invoked for target URL
      expect(edgeFetcher.fetchCount, equals(1));

      // Verify ingest request was sent to /api/ingest/chapter with correct parameters
      expect(ingestRequests.length, equals(1));
      expect(ingestRequests.first['source_id'], equals('novelfire'));
      expect(ingestRequests.first['chapter_url'],
          equals('https://source.com/ch1'));
      expect(ingestRequests.first['novel_title'], equals('Solo Leveling'));
      expect(ingestRequests.first['raw_html'],
          contains('Edge fetched novel chapter'));
    });

    test(
        '503 error on /api/chapters triggers ingestion to /api/ingest/chapters',
        () async {
      mainDio.httpClientAdapter = _MockAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({
            'detail': 'Cloudflare challenge on directory',
            'needs_client_proxy': true,
            'url': 'https://source.com/novel/detail',
          }),
          503,
          headers: {
            'x-needs-client-proxy': ['true'],
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final response = await mainDio.get(
        '/api/chapters',
        queryParameters: {
          'source': 'royalroad',
          'url': 'https://source.com/novel/detail',
          'title': 'Dungeon Crawler Carl',
        },
      );

      expect(response.statusCode, equals(200));
      expect(response.data['total'], equals(1));
      expect(response.data['chapters'], isA<List>());

      expect(ingestRequests.length, equals(1));
      expect(ingestRequests.first['source_id'], equals('royalroad'));
      expect(ingestRequests.first['novel_url'],
          equals('https://source.com/novel/detail'));
      expect(ingestRequests.first['title'], equals('Dungeon Crawler Carl'));
    });

    test('503 error on /api/search triggers ingestion to /api/ingest/search',
        () async {
      mainDio.httpClientAdapter = _MockAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({
            'detail': 'Cloudflare challenge on search',
            'needs_client_proxy': true,
            'url': 'https://novelfire.net/search?keyword=mysteries',
            'source': 'novelfire',
            'query': 'mysteries',
          }),
          503,
          headers: {
            'x-needs-client-proxy': ['true'],
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final response = await mainDio.get(
        '/api/search',
        queryParameters: {
          'source': 'novelfire',
          'q': 'mysteries',
        },
      );

      expect(response.statusCode, equals(200));
      expect(response.data['total'], equals(1));
      expect(response.data['query'], equals('mysteries'));
      expect(response.data['results'], isA<List>());

      expect(edgeFetcher.fetchCount, equals(1));
      expect(ingestRequests.length, equals(1));
      expect(ingestRequests.first['source_id'], equals('novelfire'));
      expect(ingestRequests.first['query'], equals('mysteries'));
      expect(ingestRequests.first['raw_html'],
          contains('Edge fetched novel chapter'));
    });

    test('overlapping requests wait for the same response', () async {
      edgeFetcher.gate = Completer<void>();
      mainDio.httpClientAdapter = _MockAdapter((options) async =>
          ResponseBody.fromString(
              jsonEncode({
                'needs_client_proxy': true,
                'url': 'https://source.com/ch1'
              }),
              503,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType]
              }));
      final requests = Future.wait(List.generate(
          2,
          (_) => mainDio.get('/api/read', queryParameters: {
                'source': 'novelfire',
                'url': 'https://source.com/ch1'
              })));
      await pumpEventQueue();
      edgeFetcher.gate!.complete();
      final results = await requests;
      expect(results.length, 2);
      expect(edgeFetcher.fetchCount, 1);
      expect(ingestRequests, hasLength(1));
    });

    test('Consecutive 503 challenges trigger infinite loop guard and abort',
        () async {
      // Ingest endpoint also returns 503 or fails repeatedly
      ingestDio.httpClientAdapter = _MockAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({'detail': 'Still 503'}),
          503,
          headers: {
            'x-needs-client-proxy': ['true']
          },
        );
      });

      mainDio.httpClientAdapter = _MockAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({
            'detail': 'Cloudflare loop',
            'needs_client_proxy': true,
            'url': 'https://source.com/ch1',
          }),
          503,
          headers: {
            'x-needs-client-proxy': ['true'],
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      expect(
        () => mainDio.get(
          '/api/read',
          queryParameters: {
            'source': 'novelfire',
            'url': 'https://source.com/ch1',
          },
        ),
        throwsA(
          isA<DioException>().having(
            (e) => e.error,
            'error',
            isA<ScrapingUnavailableException>(),
          ),
        ),
      );
    });

    test('Edge fetcher failure propagates ScrapingUnavailableException',
        () async {
      edgeFetcher.shouldThrow = true;

      mainDio.httpClientAdapter = _MockAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({
            'detail': 'Cloudflare challenge',
            'needs_client_proxy': true,
            'url': 'https://source.com/ch1',
          }),
          503,
          headers: {
            'x-needs-client-proxy': ['true'],
          },
        );
      });

      expect(
        () => mainDio.get(
          '/api/read',
          queryParameters: {
            'source': 'novelfire',
            'url': 'https://source.com/ch1',
          },
        ),
        throwsA(
          isA<DioException>().having(
            (e) => e.error,
            'error',
            isA<ScrapingUnavailableException>(),
          ),
        ),
      );
    });
  });
}

class _MockAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) _handler;

  _MockAdapter(this._handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}
