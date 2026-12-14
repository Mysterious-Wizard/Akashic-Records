import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database.dart';
import '../../core/models/chapter_directory_item.dart';
import '../../core/models/novel_search_result.dart';
import '../../core/models/standardized_chapter.dart';
import '../../core/network/api_service.dart';
import '../../core/network/exceptions.dart';
import '../../core/services/chapter_crypto_service.dart';

final novelRepositoryProvider = Provider<NovelRepository>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  final db = ref.watch(databaseProvider);
  final cryptoService = ref.watch(chapterCryptoServiceProvider);
  return NovelRepository(
    apiService: apiService,
    db: db,
    cryptoService: cryptoService,
  );
});

class NovelRepository {
  final ApiService _apiService;
  final AppDatabase _db;
  final ChapterCryptoService _cryptoService;

  NovelRepository({
    required ApiService apiService,
    required AppDatabase db,
    required ChapterCryptoService cryptoService,
  })  : _apiService = apiService,
        _db = db,
        _cryptoService = cryptoService;

  Future<SearchResponse> searchNovels(
    String query, {
    String? source,
    bool forceRefresh = false,
  }) {
    return _apiService.search(
      query: query,
      source: source,
      forceRefresh: forceRefresh,
    );
  }

  Future<ChapterListResponse> getChapters(
    String source,
    String novelUrl, {
    bool forceRefresh = false,
  }) {
    return _apiService.getChapters(
      source: source,
      novelUrl: novelUrl,
      forceRefresh: forceRefresh,
    );
  }

  /// Strict local offline chapter retrieval: zero network calls, throws on missing or malformed cache.
  Future<StandardizedChapter> getLocalChapterContent({
    required String source,
    required String chapterUrl,
    String? novelUrl,
  }) async {
    var query = _db.select(_db.downloadedChapters)
      ..where(
          (t) => t.chapterUrl.equals(chapterUrl) & t.sourceId.equals(source));

    if (novelUrl != null && novelUrl.isNotEmpty) {
      query = query..where((t) => t.novelUrl.equals(novelUrl));
    }

    final localChapter = await query.getSingleOrNull();

    if (localChapter == null) {
      throw LocalChapterNotFoundException(
        chapterUrl: chapterUrl,
        novelUrl: novelUrl,
        sourceId: source,
      );
    }

    try {
      final paragraphs = await _cryptoService.decryptChapter(
        ciphertext: localChapter.encryptedPayload,
        nonce: localChapter.nonce,
        authTag: localChapter.authTag,
        sourceId: localChapter.sourceId,
        chapterUrl: localChapter.chapterUrl,
      );

      return StandardizedChapter(
        title: localChapter.chapterTitle,
        chapterNumber: localChapter.chapterNumber,
        paragraphs: paragraphs,
        prevChapterUrl: localChapter.prevChapterUrl,
        nextChapterUrl: localChapter.nextChapterUrl,
        sourceId: localChapter.sourceId,
        fromCache: true,
        elapsedMs: 0.0,
      );
    } on ChapterIntegrityException {
      rethrow;
    } catch (e, st) {
      throw MalformedCachedChapterException(
        chapterUrl: chapterUrl,
        cause: e,
        stackTrace: st,
      );
    }
  }

  /// Cache-first check for chapter content against Drift local SQLite database.
  Future<StandardizedChapter> getChapterContent(
    String source,
    String chapterUrl, {
    String? novelTitle,
    String? novelUrl,
  }) async {
    // 1. Check local DB
    var query = _db.select(_db.downloadedChapters)
      ..where((t) => t.chapterUrl.equals(chapterUrl));
    if (novelUrl != null && novelUrl.isNotEmpty) {
      query = query..where((t) => t.novelUrl.equals(novelUrl));
    }

    final localChapter = await query.getSingleOrNull();

    if (localChapter != null) {
      try {
        final paragraphs = await _cryptoService.decryptChapter(
          ciphertext: localChapter.encryptedPayload,
          nonce: localChapter.nonce,
          authTag: localChapter.authTag,
          sourceId: localChapter.sourceId,
          chapterUrl: localChapter.chapterUrl,
        );

        return StandardizedChapter(
          title: localChapter.chapterTitle,
          chapterNumber: localChapter.chapterNumber,
          paragraphs: paragraphs,
          prevChapterUrl: localChapter.prevChapterUrl,
          nextChapterUrl: localChapter.nextChapterUrl,
          sourceId: localChapter.sourceId,
          fromCache: true,
          elapsedMs: 0.0,
        );
      } catch (_) {
        // If malformed or integrity fails in cache-first mode, fall back to online fetch
      }
    }

    // 2. Fetch from network
    return _apiService.getChapterContent(
      source: source,
      chapterUrl: chapterUrl,
      novelTitle: novelTitle,
    );
  }
}
