import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chapter_directory_item.dart';
import '../models/ingest_payloads.dart';
import '../models/novel_search_result.dart';
import '../models/source_item.dart';
import '../models/standardized_chapter.dart';
import 'api_client.dart';
import 'exceptions.dart';
import '../services/chapter_crypto_service.dart';

class ApiService {
  final Dio _dio;
  final _pending = <String, Future<Response>>{};

  // Refresh gestures, prefetch and reader navigation can request the same page.
  Future<Response> _get(String path, {Map<String, dynamic>? queryParameters}) {
    final key = jsonEncode([path, queryParameters]);
    return _pending.putIfAbsent(
        key,
        () => _request(path, queryParameters).whenComplete(() {
              _pending.remove(key);
            }));
  }

  Future<Response> _request(String path, Map<String, dynamic>? params) async {
    try {
      return await _dio.get(path,
          queryParameters: params,
          options: path == '/api/chapters'
              ? Options(receiveTimeout: const Duration(seconds: 120))
              : null);
    } on DioException catch (error) {
      final transient = error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.connectionError ||
          error.response?.statusCode == 502 ||
          error.response?.statusCode == 504;
      if (!transient) rethrow;
      await Future<void>.delayed(const Duration(milliseconds: 900));
      return _dio.get(path, queryParameters: params);
    }
  }

  final ChapterCryptoService _crypto;

  ApiService(this._dio, {ChapterCryptoService? crypto})
      : _crypto = crypto ?? ChapterCryptoService();

  Future<StandardizedChapter> _decodeChapter(
    Response response,
    String source,
    String chapterUrl,
  ) async {
    final json = _toMap(response.data);
    final key = response.requestOptions.extra['chapterKey'];
    if (key is! List<int> ||
        key.length != 32 ||
        json.containsKey('paragraphs')) {
      throw ChapterIntegrityException(chapterUrl: chapterUrl);
    }
    List<int> field(String name, {int? length}) {
      final value = json[name];
      if (value is String && value.isNotEmpty) {
        try {
          final bytes = base64Decode(value);
          if (length == null || bytes.length == length) return bytes;
        } on FormatException {
          throw ChapterIntegrityException(chapterUrl: chapterUrl);
        }
      }
      throw ChapterIntegrityException(chapterUrl: chapterUrl);
    }

    if (json['source_id'] != source ||
        (json['compression_type'] ?? 'gzip') != 'gzip' ||
        (json['encryption_algo'] ?? 'aes-256-gcm') != 'aes-256-gcm' ||
        (json['schema_version'] ?? 2) != 2) {
      throw ChapterIntegrityException(chapterUrl: chapterUrl);
    }
    final paragraphs = await _crypto.decryptChapter(
      keyOverride: key,
      ciphertext: field('encrypted_payload'),
      nonce: field('nonce', length: 12),
      authTag: field('auth_tag', length: 16),
      sourceId: source,
      chapterUrl: chapterUrl,
    );
    return StandardizedChapter.fromJson({...json, 'paragraphs': paragraphs});
  }

  Map<String, dynamic> _toMap(dynamic data) => data is String
      ? jsonDecode(data) as Map<String, dynamic>
      : data as Map<String, dynamic>;

  /// Fetch registered source adapters
  Future<List<SourceItem>> getSources() async {
    final response = await _get('/api/sources');
    final data = response.data;
    final list = data is String
        ? jsonDecode(data) as List<dynamic>
        : data as List<dynamic>;
    return list
        .map((item) => SourceItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Multi-source or scoped novel search
  Future<SearchResponse> search({
    required String query,
    String? source,
    bool forceRefresh = false,
  }) async {
    final response = await _get(
      '/api/search',
      queryParameters: {
        'q': query,
        if (source != null && source.isNotEmpty) 'source': source,
        'force_refresh': forceRefresh,
      },
    );
    return SearchResponse.fromJson(_toMap(response.data));
  }

  /// Alias for search
  Future<SearchResponse> searchNovels({
    required String query,
    String? source,
    bool forceRefresh = false,
  }) =>
      search(query: query, source: source, forceRefresh: forceRefresh);

  /// Novel overview & chapter directory
  Future<ChapterListResponse> getChapters({
    required String source,
    required String novelUrl,
    bool forceRefresh = false,
  }) async {
    final response = await _get(
      '/api/chapters',
      queryParameters: {
        'source': source,
        'url': novelUrl,
        'force_refresh': forceRefresh,
      },
    );
    return ChapterListResponse.fromJson(_toMap(response.data));
  }

  /// Standardized purified chapter text
  Future<StandardizedChapter> getChapterContent({
    required String source,
    required String chapterUrl,
    String? novelTitle,
  }) async {
    final response = await _get(
      '/api/read',
      queryParameters: {
        'source': source,
        'url': chapterUrl,
        if (novelTitle != null) 'novel_title': novelTitle,
      },
    );
    return _decodeChapter(response, source, chapterUrl);
  }

  /// Alias for getChapterContent
  Future<StandardizedChapter> getChapter({
    required String source,
    required String chapterUrl,
    String? novelTitle,
  }) =>
      getChapterContent(
        source: source,
        chapterUrl: chapterUrl,
        novelTitle: novelTitle,
      );

  /// Ingest client-scraped chapter HTML directly
  Future<StandardizedChapter> ingestChapter(
    IngestChapterRequest request,
  ) async {
    final response = await _dio.post(
      '/api/ingest/chapter',
      data: request.toJson(),
    );
    return _decodeChapter(response, request.sourceId, request.chapterUrl);
  }

  /// Ingest client-scraped directory HTML directly
  Future<ChapterListResponse> ingestChapterList(
    IngestChapterListRequest request,
  ) async {
    final response = await _dio.post(
      '/api/ingest/chapters',
      data: request.toJson(),
    );
    return ChapterListResponse.fromJson(_toMap(response.data));
  }
}

final apiServiceProvider = Provider<ApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiService(dio, crypto: ref.watch(chapterCryptoServiceProvider));
});
