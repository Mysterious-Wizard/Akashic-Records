import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/database/database.dart';
import '../../core/models/chapter_directory_item.dart';
import '../../core/network/api_service.dart';
import '../../core/network/base_url_provider.dart';
import '../../core/services/chapter_crypto_service.dart';
import '../../core/utils/canonical_url.dart';

class NovelMetadata {
  final String title;
  final String? coverUrl;

  const NovelMetadata({required this.title, this.coverUrl});

  Map<String, dynamic> toJson() => {'title': title, 'coverUrl': coverUrl};

  factory NovelMetadata.fromJson(Map<String, dynamic> json) => NovelMetadata(
        title: json['title'] as String? ?? '',
        coverUrl: json['coverUrl'] as String?,
      );
}

class DownloadedNovelSummary {
  final String sourceId;
  final String novelUrl;
  final int count;
  final String? lastChapterTitle;
  final DateTime lastDownloadedAt;

  const DownloadedNovelSummary({
    required this.sourceId,
    required this.novelUrl,
    required this.count,
    this.lastChapterTitle,
    required this.lastDownloadedAt,
  });
}

class LibraryNovelItem {
  final String id;
  final String sourceId;
  final String novelUrl;
  final String title;
  final String? coverUrl;
  final double? lastReadChapterIndex;
  final String? lastReadChapterTitle;
  final int totalChapters;
  final int downloadedCount;
  final bool isSaved;
  final bool isDownloaded;
  final DateTime updatedAt;

  const LibraryNovelItem({
    required this.id,
    required this.sourceId,
    required this.novelUrl,
    required this.title,
    this.coverUrl,
    this.lastReadChapterIndex,
    this.lastReadChapterTitle,
    this.totalChapters = 0,
    this.downloadedCount = 0,
    this.isSaved = false,
    this.isDownloaded = false,
    required this.updatedAt,
  });
}

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  final db = ref.watch(databaseProvider);
  final apiService = ref.watch(apiServiceProvider);
  final cryptoService = ref.watch(chapterCryptoServiceProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  return LibraryRepository(
    db: db,
    apiService: apiService,
    cryptoService: cryptoService,
    prefs: prefs,
  );
});

final savedNovelsStreamProvider = StreamProvider<List<SavedNovel>>((ref) {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.watchSavedNovels();
});

final downloadedNovelUrlsStreamProvider = StreamProvider<Set<String>>((ref) {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.watchDownloadedNovelUrls();
});

final downloadedNovelsSummaryStreamProvider =
    StreamProvider<List<DownloadedNovelSummary>>((ref) {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.watchDownloadedNovelsSummary();
});

final ongoingReadingStreamProvider =
    StreamProvider<List<ReadingProgressData>>((ref) {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.watchOngoingReading();
});

/// Unified library provider: displays the union of saved novels and downloaded novels,
/// deduplicated by canonical source + novel identity. Does not automatically bookmark downloaded novels.
final libraryNovelsProvider =
    Provider<AsyncValue<List<LibraryNovelItem>>>((ref) {
  final savedNovelsAsync = ref.watch(savedNovelsStreamProvider);
  final downloadedSummariesAsync =
      ref.watch(downloadedNovelsSummaryStreamProvider);
  final downloadedUrlsAsync = ref.watch(downloadedNovelUrlsStreamProvider);
  final progressListAsync = ref.watch(ongoingReadingStreamProvider);

  if (savedNovelsAsync.hasError) {
    return AsyncValue.error(
        savedNovelsAsync.error!, savedNovelsAsync.stackTrace!);
  }
  if (downloadedSummariesAsync.hasError) {
    return AsyncValue.error(
        downloadedSummariesAsync.error!, downloadedSummariesAsync.stackTrace!);
  }

  if (savedNovelsAsync.isLoading || downloadedSummariesAsync.isLoading) {
    return const AsyncValue.loading();
  }

  final savedNovels = savedNovelsAsync.value ?? [];
  final downloadedSummaries = downloadedSummariesAsync.value ?? [];
  final downloadedUrls = downloadedUrlsAsync.value ?? <String>{};
  final progressList = progressListAsync.value ?? [];
  final repo = ref.watch(libraryRepositoryProvider);

  // Index reading progress by canonical key
  final progressMap = <String, ReadingProgressData>{};
  for (final p in progressList) {
    final key =
        '${normalizeSourceId(p.sourceId)}::${normalizeNovelUrl(p.novelUrl)}';
    progressMap.putIfAbsent(key, () => p);
  }

  // Index downloaded summaries by canonical key
  final downloadedMap = <String, DownloadedNovelSummary>{};
  for (final d in downloadedSummaries) {
    final key =
        '${normalizeSourceId(d.sourceId)}::${normalizeNovelUrl(d.novelUrl)}';
    downloadedMap.putIfAbsent(key, () => d);
  }

  // Deduplication map by canonical key
  final Map<String, LibraryNovelItem> unionMap = {};

  // 1. Process saved novels
  for (final s in savedNovels) {
    final key =
        '${normalizeSourceId(s.sourceId)}::${normalizeNovelUrl(s.novelUrl)}';
    final dl = downloadedMap[key];
    final pr = progressMap[key];
    final isDownloaded = (dl?.count ?? 0) > 0 ||
        downloadedUrls.contains(s.novelUrl) ||
        downloadedUrls.contains(normalizeNovelUrl(s.novelUrl));

    final meta = repo.getCachedNovelMetadata(s.sourceId, s.novelUrl);
    final cover = s.coverUrl ?? pr?.coverUrl ?? meta?.coverUrl;

    unionMap[key] = LibraryNovelItem(
      id: s.id,
      sourceId: s.sourceId,
      novelUrl: s.novelUrl,
      title: s.title,
      coverUrl: cover,
      lastReadChapterIndex: pr?.chapterNumber ?? s.lastReadChapterIndex,
      lastReadChapterTitle: pr?.chapterTitle,
      totalChapters: s.totalChapters > 0 ? s.totalChapters : (dl?.count ?? 0),
      downloadedCount: dl?.count ?? (isDownloaded ? 1 : 0),
      isSaved: true,
      isDownloaded: isDownloaded,
      updatedAt: s.updatedAt,
    );
  }

  // 2. Process novels with downloaded chapters that are not bookmarked
  for (final dl in downloadedSummaries) {
    final key =
        '${normalizeSourceId(dl.sourceId)}::${normalizeNovelUrl(dl.novelUrl)}';
    if (!unionMap.containsKey(key)) {
      final pr = progressMap[key];
      final meta = repo.getCachedNovelMetadata(dl.sourceId, dl.novelUrl);
      final title = (pr != null && pr.novelTitle.isNotEmpty)
          ? pr.novelTitle
          : (meta != null && meta.title.isNotEmpty)
              ? meta.title
              : repo.extractTitleFromUrl(dl.novelUrl);
      final cover = pr?.coverUrl ?? meta?.coverUrl;

      unionMap[key] = LibraryNovelItem(
        id: '${normalizeSourceId(dl.sourceId)}_${dl.novelUrl.hashCode.abs()}',
        sourceId: dl.sourceId,
        novelUrl: dl.novelUrl,
        title: title,
        coverUrl: cover,
        lastReadChapterIndex: pr?.chapterNumber,
        lastReadChapterTitle: pr?.chapterTitle,
        totalChapters: dl.count,
        downloadedCount: dl.count,
        isSaved: false, // Do NOT automatically bookmark!
        isDownloaded: true,
        updatedAt: pr?.lastReadAt ?? dl.lastDownloadedAt,
      );
    }
  }

  final list = unionMap.values.toList();
  list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  return AsyncValue.data(list);
});

class LibraryRepository {
  final AppDatabase _db;
  final ApiService _apiService;
  final ChapterCryptoService _cryptoService;
  final SharedPreferences? _prefs;
  final Map<String, NovelMetadata> _memoryMetaCache = {};

  LibraryRepository({
    required AppDatabase db,
    required ApiService apiService,
    required ChapterCryptoService cryptoService,
    SharedPreferences? prefs,
  })  : _db = db,
        _apiService = apiService,
        _cryptoService = cryptoService,
        _prefs = prefs;

  void cacheNovelMetadata(String sourceId, String novelUrl, String title, [String? coverUrl]) {
    final sId = normalizeSourceId(sourceId);
    final nUrl = normalizeNovelUrl(novelUrl);
    final key = 'novel_meta_${sId}_$nUrl';
    final meta = NovelMetadata(
      title: title,
      coverUrl: coverUrl?.trim().isNotEmpty == true
          ? coverUrl
          : getCachedNovelMetadata(sId, nUrl)?.coverUrl,
    );
    _memoryMetaCache[key] = meta;
    if (_prefs != null) {
      _prefs.setString(key, jsonEncode(meta.toJson()));
    }
  }

  NovelMetadata? getCachedNovelMetadata(String sourceId, String novelUrl) {
    final sId = normalizeSourceId(sourceId);
    final nUrl = normalizeNovelUrl(novelUrl);
    final key = 'novel_meta_${sId}_$nUrl';
    if (_memoryMetaCache.containsKey(key)) {
      return _memoryMetaCache[key];
    }
    if (_prefs != null) {
      final jsonStr = _prefs.getString(key);
      if (jsonStr != null) {
        try {
          final data = jsonDecode(jsonStr);
          final meta = NovelMetadata.fromJson(data);
          _memoryMetaCache[key] = meta;
          return meta;
        } catch (_) {}
      }
    }
    return null;
  }

  String extractTitleFromUrl(String novelUrl) {
    final uri = Uri.tryParse(novelUrl);
    String segment = uri?.pathSegments.isNotEmpty == true
        ? uri!.pathSegments.lastWhere((s) => s.isNotEmpty, orElse: () => '')
        : '';
    if (segment.endsWith('.html') || segment.endsWith('.htm')) {
      segment = segment.replaceAll(RegExp(r'\.html?$'), '');
    }
    segment = segment.replaceAll(RegExp(r'[-_]'), ' ').trim();
    if (segment.isNotEmpty) {
      return segment.split(' ').map((word) {
        if (word.isEmpty) return '';
        return '${word[0].toUpperCase()}${word.substring(1)}';
      }).join(' ');
    }
    return 'Novel';
  }

  Stream<List<SavedNovel>> watchSavedNovels() {
    return (_db.select(_db.savedNovels)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc)
          ]))
        .watch();
  }

  Future<List<SavedNovel>> getSavedNovels() {
    return (_db.select(_db.savedNovels)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc)
          ]))
        .get();
  }

  Future<bool> isNovelSaved(String novelId) async {
    final count = await (_db.select(_db.savedNovels)
          ..where((t) => t.id.equals(novelId)))
        .get();
    return count.isNotEmpty;
  }

  Future<void> saveNovel(SavedNovelsCompanion novel) async {
    await _db.into(_db.savedNovels).insertOnConflictUpdate(novel);
  }

  Future<void> removeNovel(String novelId) async {
    await (_db.delete(_db.savedNovels)..where((t) => t.id.equals(novelId)))
        .go();
  }

  // Reading Progress (stored exclusively in ReadingProgress table)
  Stream<List<ReadingProgressData>> watchOngoingReading({int limit = 10}) {
    return (_db.select(_db.readingProgress)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.lastReadAt, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.sourceId, mode: OrderingMode.asc),
            (t) => OrderingTerm(expression: t.novelUrl, mode: OrderingMode.asc),
          ])
          ..limit(limit))
        .watch();
  }

  Future<List<ReadingProgressData>> getOngoingReading({int limit = 10}) {
    return (_db.select(_db.readingProgress)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.lastReadAt, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.sourceId, mode: OrderingMode.asc),
            (t) => OrderingTerm(expression: t.novelUrl, mode: OrderingMode.asc),
          ])
          ..limit(limit))
        .get();
  }

  Stream<ReadingProgressData?> watchReadingProgress(String sourceId, String novelUrl) {
    final source = normalizeSourceId(sourceId);
    final url = normalizeNovelUrl(novelUrl);
    return (_db.select(_db.readingProgress)
          ..where((row) => row.sourceId.equals(source) & row.novelUrl.equals(url)))
        .watchSingleOrNull();
  }

  Future<ReadingProgressData?> getReadingProgress({
    required String sourceId,
    required String novelUrl,
  }) {
    final sId = normalizeSourceId(sourceId);
    final nUrl = normalizeNovelUrl(novelUrl);
    return (_db.select(_db.readingProgress)
          ..where((t) => t.sourceId.equals(sId) & t.novelUrl.equals(nUrl)))
        .getSingleOrNull();
  }

  Future<void> saveReadingProgress({
    required String sourceId,
    required String novelUrl,
    String? novelTitle,
    String? coverUrl,
    required String chapterUrl,
    String? chapterTitle,
    double? chapterNumber,
    int paragraphIndex = 0,
    int paragraphOffset = 0,
    double scrollOffset = 0.0,
    DateTime? lastReadAt,
  }) async {
    final sId = normalizeSourceId(sourceId);
    final nUrl = normalizeNovelUrl(novelUrl);
    final timestamp = lastReadAt ?? DateTime.now();

    await _db.into(_db.readingProgress).insertOnConflictUpdate(
          ReadingProgressCompanion.insert(
            sourceId: sId,
            novelUrl: nUrl,
            novelTitle: Value(novelTitle ?? ''),
            coverUrl: coverUrl?.trim().isNotEmpty == true
                ? Value(coverUrl)
                : const Value.absent(),
            chapterUrl: chapterUrl,
            chapterTitle: Value(chapterTitle),
            chapterNumber: Value(chapterNumber),
            paragraphIndex: Value(paragraphIndex),
            paragraphOffset: Value(paragraphOffset),
            scrollOffset: Value(scrollOffset),
            lastReadAt: timestamp,
          ),
        );
  }

  Future<void> deleteReadingProgress({
    required String sourceId,
    required String novelUrl,
  }) async {
    final sId = normalizeSourceId(sourceId);
    final nUrl = normalizeNovelUrl(novelUrl);
    await (_db.delete(_db.readingProgress)
          ..where((t) => t.sourceId.equals(sId) & t.novelUrl.equals(nUrl)))
        .go();
  }

  // Legacy compatibility redirect: writes to ReadingProgress
  Future<void> updateReadingProgress({
    required String novelId,
    required String chapterUrl,
    required double chapterIndex,
    required double scrollOffset,
    String? sourceId,
    String? novelUrl,
  }) async {
    // Look up saved novel if sourceId/novelUrl not directly provided
    String sId = sourceId ?? '';
    String nUrl = novelUrl ?? '';
    String title = '';
    String? cover;

    if (sId.isEmpty || nUrl.isEmpty) {
      final novel = await (_db.select(_db.savedNovels)
            ..where((t) => t.id.equals(novelId)))
          .getSingleOrNull();
      if (novel != null) {
        sId = novel.sourceId;
        nUrl = novel.novelUrl;
        title = novel.title;
        cover = novel.coverUrl;
      } else {
        // Parse from composite novelId fallback: source_hash
        final parts = novelId.split('_');
        sId = parts.isNotEmpty ? parts.first : 'default';
        nUrl = novelId;
      }
    }

    await saveReadingProgress(
      sourceId: sId,
      novelUrl: nUrl,
      novelTitle: title,
      coverUrl: cover,
      chapterUrl: chapterUrl,
      chapterNumber: chapterIndex,
      scrollOffset: scrollOffset,
    );
  }

  Future<bool> isChapterDownloaded(String chapterUrl) async {
    final res = await (_db.select(_db.downloadedChapters)
          ..where((t) => t.chapterUrl.equals(chapterUrl)))
        .get();
    return res.isNotEmpty;
  }

  Stream<Set<String>> watchDownloadedNovelUrls() {
    return (_db.selectOnly(_db.downloadedChapters, distinct: true)
          ..addColumns([_db.downloadedChapters.novelUrl]))
        .watch()
        .map((rows) =>
            rows.map((r) => r.read(_db.downloadedChapters.novelUrl)!).toSet());
  }

  Stream<List<DownloadedNovelSummary>> watchDownloadedNovelsSummary() {
    return (_db.select(_db.downloadedChapters)
          ..orderBy([
            (t) => OrderingTerm(
                expression: t.downloadedAt, mode: OrderingMode.desc)
          ]))
        .watch()
        .map((rows) {
      final Map<String, DownloadedNovelSummary> map = {};
      for (final row in rows) {
        final sId = normalizeSourceId(row.sourceId);
        final nUrl = normalizeNovelUrl(row.novelUrl);
        final key = '$sId::$nUrl';
        if (!map.containsKey(key)) {
          map[key] = DownloadedNovelSummary(
            sourceId: row.sourceId,
            novelUrl: row.novelUrl,
            count: 1,
            lastChapterTitle: row.chapterTitle,
            lastDownloadedAt: row.downloadedAt,
          );
        } else {
          final existing = map[key]!;
          map[key] = DownloadedNovelSummary(
            sourceId: existing.sourceId,
            novelUrl: existing.novelUrl,
            count: existing.count + 1,
            lastChapterTitle: existing.lastChapterTitle,
            lastDownloadedAt: row.downloadedAt.isAfter(existing.lastDownloadedAt)
                ? row.downloadedAt
                : existing.lastDownloadedAt,
          );
        }
      }
      return map.values.toList();
    });
  }

  Future<Set<String>> getDownloadedNovelUrls() async {
    final rows = await (_db.selectOnly(_db.downloadedChapters, distinct: true)
          ..addColumns([_db.downloadedChapters.novelUrl]))
        .get();
    return rows.map((r) => r.read(_db.downloadedChapters.novelUrl)!).toSet();
  }

  Future<bool> hasDownloadedChapters(String novelUrl) async {
    final res = await (_db.select(_db.downloadedChapters)
          ..where((t) => t.novelUrl.equals(novelUrl))
          ..limit(1))
        .get();
    return res.isNotEmpty;
  }

  Stream<List<DownloadedChapter>> watchDownloadedChapters(String novelUrl) {
    return (_db.select(_db.downloadedChapters)
          ..where((t) => t.novelUrl.equals(novelUrl))
          ..orderBy([
            (t) => OrderingTerm(expression: t.chapterNumber),
            (t) => OrderingTerm(expression: t.chapterUrl),
            (t) => OrderingTerm(expression: t.downloadedAt),
          ]))
        .watch();
  }

  Future<List<DownloadedChapter>> getDownloadedChapters(String novelUrl) {
    return (_db.select(_db.downloadedChapters)
          ..where((t) => t.novelUrl.equals(novelUrl))
          ..orderBy([
            (t) => OrderingTerm(expression: t.chapterNumber),
            (t) => OrderingTerm(expression: t.chapterUrl),
            (t) => OrderingTerm(expression: t.downloadedAt),
          ]))
        .get();
  }

  Future<void> downloadChapter({
    required String sourceId,
    required String novelUrl,
    required String chapterUrl,
    required String chapterTitle,
    required double chapterNumber,
    String? novelTitle,
    String? coverUrl,
  }) async {
    if (novelTitle != null && novelTitle.isNotEmpty) {
      cacheNovelMetadata(sourceId, novelUrl, novelTitle, coverUrl);
    }

    final chapter = await _apiService.getChapterContent(
      source: sourceId,
      chapterUrl: chapterUrl,
      novelTitle: novelTitle,
    );

    // Encrypt paragraphs in background isolate via AES-256-GCM + Gzip
    final envelope = await _cryptoService.encryptChapter(
      paragraphs: chapter.paragraphs,
      sourceId: sourceId,
      chapterUrl: chapterUrl,
    );

    await _db.into(_db.downloadedChapters).insertOnConflictUpdate(
          DownloadedChaptersCompanion.insert(
            chapterUrl: chapterUrl,
            novelUrl: novelUrl,
            sourceId: sourceId,
            chapterTitle:
                chapterTitle.isNotEmpty ? chapterTitle : chapter.title,
            chapterNumber: chapter.chapterNumber ?? chapterNumber,
            encryptedPayload: Uint8List.fromList(envelope.ciphertext),
            nonce: Uint8List.fromList(envelope.nonce),
            authTag: Uint8List.fromList(envelope.authTag),
            prevChapterUrl: Value(chapter.prevChapterUrl),
            nextChapterUrl: Value(chapter.nextChapterUrl),
            downloadedAt: DateTime.now(),
          ),
        );
  }

  Future<void> downloadChaptersBatch({
    required String sourceId,
    required String novelUrl,
    required List<ChapterDirectoryItem> chapters,
    String? novelTitle,
    int concurrency = 3,
    void Function(int completed, int total)? onProgress,
  }) async {
    int completed = 0;
    final total = chapters.length;

    for (var i = 0; i < chapters.length; i += concurrency) {
      final end = (i + concurrency < chapters.length)
          ? i + concurrency
          : chapters.length;
      final chunk = chapters.sublist(i, end);

      await Future.wait(
        chunk.map((item) async {
          try {
            await downloadChapter(
              sourceId: sourceId,
              novelUrl: novelUrl,
              chapterUrl: item.url,
              chapterTitle: item.title,
              chapterNumber: item.chapterNumber ?? 0.0,
              novelTitle: novelTitle,
            );
          } catch (_) {
            // Ignore single chapter failure in batch
          } finally {
            completed++;
            onProgress?.call(completed, total);
          }
        }),
      );
    }
  }

  Future<void> deleteDownloadedChapter(String chapterUrl) async {
    await (_db.delete(_db.downloadedChapters)
          ..where((t) => t.chapterUrl.equals(chapterUrl)))
        .go();
  }

  Future<void> deleteDownloadedChaptersForNovel(String novelUrl) async {
    final nUrl = normalizeNovelUrl(novelUrl);
    await (_db.delete(_db.downloadedChapters)
          ..where((t) => t.novelUrl.equals(novelUrl) | t.novelUrl.equals(nUrl)))
        .go();
  }
}
