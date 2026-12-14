import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/chapter_directory_item.dart';
import '../../core/models/standardized_chapter.dart';
import '../../core/utils/canonical_url.dart';
import '../novel_detail/novel_repository.dart';

final chapterPrefetchManagerProvider = Provider<ChapterPrefetchManager>((ref) {
  final novelRepo = ref.watch(novelRepositoryProvider);
  return ChapterPrefetchManager(novelRepo: novelRepo);
});

/// Manages background prefetching, memory caching, and in-flight request deduplication.
/// Guarantees zero network requests in strict offline mode and discards stale requests on novel switch.
class ChapterPrefetchManager {
  final NovelRepository _novelRepo;

  String _currentNovelUrl = '';
  String _currentSourceId = '';
  int _sessionToken = 0;
  bool? _localMode;
  int _window = 0;
  Future<void> _queue = Future.value();
  final _sinceLastFetch = Stopwatch();

  void _selectMode(bool local) {
    if (_localMode != null && _localMode != local) reset();
    _localMode = local;
  }

  // In-memory cache for prefetched / loaded chapters
  final Map<String, StandardizedChapter> _cache = {};

  // Map of active in-flight requests to deduplicate concurrent requests for the same chapter
  final Map<String, Future<StandardizedChapter>> _inFlight = {};

  ChapterPrefetchManager({required NovelRepository novelRepo})
      : _novelRepo = novelRepo;

  /// Sets the active novel context. If changed, clears memory cache and discards in-flight requests.
  void setNovel({required String sourceId, required String novelUrl}) {
    final sId = normalizeSourceId(sourceId);
    final nUrl = normalizeNovelUrl(novelUrl);
    if (_currentSourceId != sId || _currentNovelUrl != nUrl) {
      reset();
      _currentSourceId = sId;
      _currentNovelUrl = nUrl;
    }
  }

  /// Invalidate cache and cancel session tracking.
  void reset() {
    _sessionToken++;
    _window++;
    _queue = Future.value();
    _sinceLastFetch.stop();
    _cache.clear();
    _inFlight.clear();
  }

  bool isCached(String chapterUrl) => _cache.containsKey(chapterUrl);

  StandardizedChapter? getCached(String chapterUrl) => _cache[chapterUrl];

  /// Retrieves a chapter from cache, or joins an in-flight request, or initiates a fetch.
  Future<StandardizedChapter> getOrFetchChapter({
    required ChapterDirectoryItem item,
    required String novelTitle,
    required bool isLocalMode,
  }) async {
    _selectMode(isLocalMode);
    final url = item.url;

    // 1. Check in-memory prefetch cache
    if (_cache.containsKey(url)) {
      return _cache[url]!;
    }

    // 2. Check in-flight requests (request deduplication)
    if (_inFlight.containsKey(url)) {
      return await _inFlight[url]!;
    }

    final token = _sessionToken;
    final novelUrl = _currentNovelUrl;
    final sourceId = _currentSourceId;

    // 3. Initiate request
    final future = _fetchChapter(
      sourceId: sourceId,
      novelUrl: novelUrl,
      novelTitle: novelTitle,
      chapterUrl: url,
      isLocalMode: isLocalMode,
    );

    _inFlight[url] = future;

    try {
      final chapter = await future;
      // Stale result check: discard if novel was switched while request was in flight
      if (_sessionToken == token && _currentNovelUrl == novelUrl) {
        _cache[url] = chapter;
      }
      return chapter;
    } finally {
      if (_sessionToken == token) {
        _inFlight.remove(url);
      }
    }
  }

  /// Prefetches the next [count] chapters in the background gently with a spacing delay
  /// (3-5 seconds between each prefetch request) to avoid slamming backend or proxy.
  /// Separate from intentional downloads: never writes to downloaded_chapters table.
  /// Strict offline mode: queries local Drift cache only, zero network requests.
  void prefetchNextChapters({
    required List<ChapterDirectoryItem> chapters,
    required String currentChapterUrl,
    required String novelTitle,
    required bool isLocalMode,
    int count = 3,
    Duration delayBetween = const Duration(milliseconds: 3500),
  }) {
    final index = chapters.indexWhere((item) => item.url == currentChapterUrl);
    if (index < 0) return;
    _selectMode(isLocalMode);
    final window = ++_window;
    final session = _sessionToken;

    // New windows share the previous request's cooldown and supersede queued work.
    _queue = _queue.then((_) async {
      var previous = chapters[index].chapterNumber;
      for (final item in chapters.skip(index + 1).take(count).toList()) {
        if (!isLocalMode &&
            previous != null &&
            item.chapterNumber != null &&
            item.chapterNumber! > previous + 1) {
          break;
        }
        previous = item.chapterNumber;
        if (_window != window) return;
        if (isCached(item.url) || _inFlight.containsKey(item.url)) continue;
        if (!isLocalMode && _sinceLastFetch.isRunning) {
          final remaining = delayBetween - _sinceLastFetch.elapsed;
          if (remaining > Duration.zero) await Future<void>.delayed(remaining);
          if (_window != window) return;
          if (isCached(item.url) || _inFlight.containsKey(item.url)) continue;
        }
        try {
          await getOrFetchChapter(
            item: item,
            novelTitle: novelTitle,
            isLocalMode: isLocalMode,
          );
        } catch (_) {
          // Foreground reads retry failed prefetches and report errors to the UI.
        }
        if (!isLocalMode && _sessionToken == session) {
          _sinceLastFetch
            ..reset()
            ..start();
        }
      }
    });
  }

  Future<StandardizedChapter> _fetchChapter({
    required String sourceId,
    required String novelUrl,
    required String novelTitle,
    required String chapterUrl,
    required bool isLocalMode,
  }) {
    if (isLocalMode) {
      // Strict offline mode: zero network calls, throws if not found
      return _novelRepo.getLocalChapterContent(
        source: sourceId,
        chapterUrl: chapterUrl,
        novelUrl: novelUrl,
      );
    } else {
      // Online mode: cache-first Drift check, then network
      return _novelRepo.getChapterContent(
        sourceId,
        chapterUrl,
        novelTitle: novelTitle,
        novelUrl: novelUrl,
      );
    }
  }
}
