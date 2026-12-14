import '../../core/models/chapter_order.dart';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database.dart';
import '../../core/models/chapter_directory_item.dart';
import '../../core/models/chapter_directory_item.dart' as cdi;
import '../../core/widgets/app_error_widget.dart';
import '../../core/widgets/cloudflare_dialog.dart';
import '../library/library_repository.dart';
import '../reader/reader_screen.dart';
import 'novel_repository.dart';

final novelChaptersProvider = FutureProvider.family<cdi.ChapterListResponse,
    ({String source, String url, bool forceRefresh})>(
  (ref, arg) async {
    final repo = ref.watch(novelRepositoryProvider);
    return repo.getChapters(arg.source, arg.url,
        forceRefresh: arg.forceRefresh);
  },
);

final _novelDownloads = StreamProvider.autoDispose
    .family<List<DownloadedChapter>, String>((ref, url) =>
        ref.watch(libraryRepositoryProvider).watchDownloadedChapters(url));

final _novelProgress = StreamProvider.autoDispose
    .family<ReadingProgressData?, (String, String)>((ref, key) =>
        ref.watch(libraryRepositoryProvider).watchReadingProgress(key.$1, key.$2));

class NovelDetailScreen extends ConsumerStatefulWidget {
  final String novelUrl;
  final String sourceId;
  final String initialTitle;
  final String? initialCoverUrl;

  const NovelDetailScreen({
    super.key,
    required this.novelUrl,
    required this.sourceId,
    required this.initialTitle,
    this.initialCoverUrl,
  });

  @override
  ConsumerState<NovelDetailScreen> createState() => _NovelDetailScreenState();
}

class _NovelDetailScreenState extends ConsumerState<NovelDetailScreen> {
  bool _isAscending = true;
  String _chapterQuery = '';
  late final TextEditingController _chapterSearchController;
  bool _forceRefresh = false;
  bool _isDownloadingBatch = false;
  int _downloadedCount = 0;
  int _downloadTotal = 0;
  bool _cancelDownload = false;

  @override
  void initState() {
    super.initState();
    _chapterSearchController = TextEditingController();
    Future.microtask(() {
      if (mounted) {
        ref.read(libraryRepositoryProvider).cacheNovelMetadata(
              widget.sourceId,
              widget.novelUrl,
              widget.initialTitle,
              widget.initialCoverUrl,
            );
      }
    });
  }

  @override
  void dispose() {
    _chapterSearchController.dispose();
    super.dispose();
  }

  String get _novelId => '${widget.sourceId}_${widget.novelUrl.hashCode.abs()}';

  Future<void> _onRefresh() async {
    setState(() => _forceRefresh = true);
    ref.invalidate(
      novelChaptersProvider((
        source: widget.sourceId,
        url: widget.novelUrl,
        forceRefresh: true,
      )),
    );
    try {
      final updatedData = await ref.read(
        novelChaptersProvider((
          source: widget.sourceId,
          url: widget.novelUrl,
          forceRefresh: true,
        )).future,
      );

      // Update saved novel if bookmarked with fresh chapter count
      final libraryRepo = ref.read(libraryRepositoryProvider);
      final savedNovels = await libraryRepo.getSavedNovels();
      final savedNovel = savedNovels.where((n) => n.id == _novelId).firstOrNull;
      if (savedNovel != null) {
        await libraryRepo.saveNovel(
          savedNovel.toCompanion(false).copyWith(
                totalChapters: drift.Value(updatedData.chapters.length),
                updatedAt: drift.Value(DateTime.now()),
              ),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Catalog refreshed: ${updatedData.chapters.length} chapters available.'),
            backgroundColor: const Color(0xFF6C63FF),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Refresh failed: $e')),
        );
      }
    } finally {
      // Invalidate false provider as well so cache is synchronized
      ref.invalidate(
        novelChaptersProvider((
          source: widget.sourceId,
          url: widget.novelUrl,
          forceRefresh: false,
        )),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chaptersAsync = ref.watch(
      novelChaptersProvider((
        source: widget.sourceId,
        url: widget.novelUrl,
        forceRefresh: _forceRefresh,
      )),
    );
    final savedNovelsAsync = ref.watch(savedNovelsStreamProvider);
    final ongoingProgress =
        ref.watch(_novelProgress((widget.sourceId, widget.novelUrl))).value;
    final downloadedChaptersAsync = ref.watch(_novelDownloads(widget.novelUrl));

    final isSaved =
        savedNovelsAsync.value?.any((n) => n.id == _novelId) ?? false;
    final savedNovel =
        savedNovelsAsync.value?.where((n) => n.id == _novelId).firstOrNull;

    final downloadedUrls =
        downloadedChaptersAsync.value?.map((c) => c.chapterUrl).toSet() ??
            <String>{};

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: chaptersAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
        ),
        error: (err, stack) => Scaffold(
          backgroundColor: const Color(0xFF000000),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: const BackButton(color: Colors.white),
          ),
          body: AppErrorWidget(
            error: err,
            stackTrace: stack,
            onRetry: () => ref.invalidate(
              novelChaptersProvider((
                source: widget.sourceId,
                url: widget.novelUrl,
                forceRefresh: _forceRefresh,
              )),
            ),
            onGoBack: () => Navigator.of(context).pop(),
            onConfigureBackend: () => showCloudflareConfigDialog(context),
            onOpenOffline: downloadedUrls.isNotEmpty
                ? () {
                    final downloaded =
                        downloadedChaptersAsync.value ?? <DownloadedChapter>[];
                    if (downloaded.isNotEmpty) {
                      final sorted = List<DownloadedChapter>.from(downloaded)
                        ..sort((a, b) {
                          final n = a.chapterNumber.compareTo(b.chapterNumber);
                          if (n != 0) return n;
                          return a.chapterUrl.compareTo(b.chapterUrl);
                        });
                      final chs = sorted
                          .map((d) => ChapterDirectoryItem(
                                id: d.chapterUrl,
                                title: d.chapterTitle,
                                url: d.chapterUrl,
                                chapterNumber: d.chapterNumber,
                              ))
                          .toList();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ReaderScreen(
                            novelTitle: widget.initialTitle,
                            novelUrl: widget.novelUrl,
                            sourceId: widget.sourceId,
                            chapters: chs,
                            initialChapterUrl: chs.first.url,
                            isLocalMode: true,
                            coverUrl: widget.initialCoverUrl,
                          ),
                        ),
                      );
                    }
                  }
                : null,
          ),
        ),
        data: (chapterData) {
          final allChapters = orderedChapters(chapterData.chapters);
          final complete = allChapters.isNotEmpty &&
              allChapters.every((chapter) => downloadedUrls.contains(chapter.url));

          // Filter & Sort
          var displayChapters = allChapters.where((c) {
            if (_chapterQuery.trim().isEmpty) return true;
            final q = _chapterQuery.trim().toLowerCase();
            return c.title.toLowerCase().contains(q) ||
                (c.chapterNumber?.toString().contains(q) ?? false);
          }).toList();

          if (!_isAscending) {
            displayChapters = displayChapters.reversed.toList();
          }

          return RefreshIndicator(
            color: const Color(0xFF6C63FF),
            backgroundColor: const Color(0xFF1E1E1E),
            onRefresh: _onRefresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Hero App Bar
                SliverAppBar(
                  expandedHeight: 310,
                  pinned: true,
                  backgroundColor: const Color(0xFF121212),
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      tooltip: 'Refresh Chapters (Bypass Cache)',
                      onPressed: _onRefresh,
                    ),
                    IconButton(
                      icon: const Icon(Icons.cloud_sync,
                          color: Color(0xFF6C63FF)),
                      tooltip: 'Configure Backend URL',
                      onPressed: () => showCloudflareConfigDialog(context),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Backdrop Blur Image
                        if (widget.initialCoverUrl != null &&
                            widget.initialCoverUrl!.isNotEmpty)
                          CachedNetworkImage(
                            imageUrl: widget.initialCoverUrl!,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => const SizedBox(),
                          ),
                        BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                          child: Container(
                            color: Colors.black.withValues(alpha: 0.75),
                          ),
                        ),
                        // Content inside Hero
                        Positioned(
                          bottom: 20,
                          left: 20,
                          right: 20,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  width: 95,
                                  height: 140,
                                  child: widget.initialCoverUrl != null &&
                                          widget.initialCoverUrl!.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl: widget.initialCoverUrl!,
                                          fit: BoxFit.cover,
                                          errorWidget: (_, __, ___) =>
                                              Container(
                                            color: const Color(0xFF222222),
                                            child: const Icon(Icons.book,
                                                color: Colors.white24),
                                          ),
                                        )
                                      : Container(
                                          color: const Color(0xFF222222),
                                          child: const Icon(Icons.book,
                                              color: Colors.white24),
                                        ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF6C63FF)
                                            .withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                            color: const Color(0xFF6C63FF)),
                                      ),
                                      child: Text(
                                        widget.sourceId.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFB39DDB),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      widget.initialTitle,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${allChapters.length} Total Chapters',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Action Buttons Row (Bookmark & Read)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        // Start or Resume Reading
                        Expanded(
                          flex: 3,
                          child: Builder(
                            builder: (context) {
                              final resumeChapterNum = ongoingProgress?.chapterNumber ??
                                  savedNovel?.lastReadChapterIndex;
                              final resumeChapterUrl = ongoingProgress?.chapterUrl ??
                                  savedNovel?.lastReadChapterUrl;
                              final hasResume = resumeChapterUrl != null;

                              return ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6C63FF),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: const Icon(Icons.play_arrow),
                                label: Text(
                                  hasResume
                                      ? 'Resume Ch. ${resumeChapterNum != null ? (resumeChapterNum % 1 == 0 ? resumeChapterNum.toInt().toString() : resumeChapterNum.toString()) : ''}'
                                      : 'Start Reading',
                                  style:
                                      const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                onPressed: () {
                                  if (allChapters.isEmpty) return;
                                  var readerDirectory = allChapters;
                                  ChapterDirectoryItem targetChapter =
                                      allChapters.first;
                                  if (resumeChapterUrl != null) {
                                    final found = allChapters.where(
                                      (c) => c.url == resumeChapterUrl,
                                    );
                                    if (found.isNotEmpty) {
                                      targetChapter = found.first;
                                    } else if (ongoingProgress != null) {
                                      targetChapter = ChapterDirectoryItem(
                                        id: resumeChapterUrl, url: resumeChapterUrl,
                                        chapterNumber: resumeChapterNum,
                                        title: ongoingProgress.chapterTitle ?? 'Resume reading',
                                      );
                                      readerDirectory = orderedChapters([...allChapters, targetChapter]);
                                    }
                                  }

                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => ReaderScreen(
                                        novelTitle: widget.initialTitle,
                                        novelUrl: widget.novelUrl,
                                        sourceId: widget.sourceId,
                                        chapters: readerDirectory,
                                        initialChapterUrl: targetChapter.url,
                                        initialScrollOffset:
                                            ongoingProgress?.scrollOffset ?? 0.0,
                                        initialParagraphIndex:
                                            ongoingProgress?.paragraphIndex ?? 0,
                                        initialParagraphOffset:
                                            ongoingProgress?.paragraphOffset ?? 0,
                                        coverUrl: widget.initialCoverUrl,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Bookmark Toggle Button
                        Expanded(
                          flex: 2,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: BorderSide(
                                color: isSaved
                                    ? const Color(0xFF81C784)
                                    : Colors.white30,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: Icon(
                              isSaved ? Icons.bookmark : Icons.bookmark_border,
                              color: isSaved
                                  ? const Color(0xFF81C784)
                                  : Colors.white70,
                            ),
                            label: Text(
                              isSaved ? 'Saved' : 'Bookmark',
                              style: TextStyle(
                                color: isSaved
                                    ? const Color(0xFF81C784)
                                    : Colors.white70,
                                fontWeight: isSaved
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            onPressed: () async {
                              final libraryRepo =
                                  ref.read(libraryRepositoryProvider);
                              if (isSaved) {
                                await libraryRepo.removeNovel(_novelId);
                              } else {
                                final now = DateTime.now();
                                await libraryRepo.saveNovel(
                                  SavedNovelsCompanion.insert(
                                    id: _novelId,
                                    sourceId: widget.sourceId,
                                    title: widget.initialTitle,
                                    novelUrl: widget.novelUrl,
                                    coverUrl:
                                        drift.Value(widget.initialCoverUrl),
                                    totalChapters:
                                        drift.Value(allChapters.length),
                                    savedAt: now,
                                    updatedAt: now,
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Batch Download Bar with Real-time Progress & Cancel Support
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _isDownloadingBatch
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF141414),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: const Color(0xFF6C63FF)
                                      .withValues(alpha: 0.5)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF6C63FF),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Downloading: Ch. $_downloadedCount / $_downloadTotal (${_downloadTotal > 0 ? ((_downloadedCount / _downloadTotal) * 100).toInt() : 0}%)',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.redAccent,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      onPressed: () {
                                        setState(() => _cancelDownload = true);
                                      },
                                      child: const Text('Cancel',
                                          style: TextStyle(fontSize: 12)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: _downloadTotal > 0
                                        ? (_downloadedCount / _downloadTotal)
                                            .clamp(0.0, 1.0)
                                        : 0.0,
                                    backgroundColor: const Color(0xFF262626),
                                    color: const Color(0xFF6C63FF),
                                    minHeight: 4,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF141414),
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: const Color(0xFF262626)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.download_for_offline,
                                    color: Color(0xFF6C63FF), size: 22),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Batch Download',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Custom range & offline presets',
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.white54),
                                      ),
                                    ],
                                  ),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF6C63FF)
                                        .withValues(alpha: 0.2),
                                    foregroundColor: const Color(0xFFB39DDB),
                                    side: const BorderSide(
                                        color: Color(0xFF6C63FF)),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    minimumSize: Size.zero,
                                  ),
                                  onPressed: complete || allChapters.isEmpty ||
                                          !downloadedChaptersAsync.hasValue
                                      ? null
                                      : () => _showDownloadBottomSheet(
                                            context, allChapters, downloadedUrls),
                                  child: Text(complete ? 'Downloaded' : 'Custom Range',
                                      style: const TextStyle(fontSize: 12)),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // Chapter List Header & Search/Sort controls
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _chapterSearchController,
                            onChanged: (v) => setState(() => _chapterQuery = v),
                            style: const TextStyle(
                                fontSize: 13, color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Filter chapter # or title...',
                              hintStyle: const TextStyle(
                                  color: Colors.white30, fontSize: 13),
                              prefixIcon: const Icon(Icons.filter_list,
                                  size: 18, color: Colors.white54),
                              suffixIcon: _chapterQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear,
                                          size: 16, color: Colors.white54),
                                      onPressed: () {
                                        _chapterSearchController.clear();
                                        setState(() => _chapterQuery = '');
                                      },
                                    )
                                  : null,
                              filled: true,
                              fillColor: const Color(0xFF141414),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton(
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0xFF141414),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          icon: Icon(
                            _isAscending
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: Colors.white70,
                            size: 20,
                          ),
                          tooltip: _isAscending
                              ? 'Ascending 1->N'
                              : 'Descending N->1',
                          onPressed: () =>
                              setState(() => _isAscending = !_isAscending),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 12)),

                // Chapters SliverList
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final ch = displayChapters[index];
                        final isDownloaded = downloadedUrls.contains(ch.url);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF101010),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF1E1E1E)),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 2),
                            title: Text(
                              ch.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: ch.chapterNumber != null
                                ? Text(
                                    '#${ch.chapterNumber!.toStringAsFixed(1)}',
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.white38),
                                  )
                                : null,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isDownloaded)
                                  const Icon(Icons.check_circle,
                                      size: 18, color: Color(0xFF81C784))
                                else
                                  IconButton(
                                    icon: const Icon(Icons.download,
                                        size: 18, color: Colors.white38),
                                    onPressed: () => _downloadSingleChapter(ch),
                                  ),
                                const SizedBox(width: 4),
                                const Icon(Icons.chevron_right,
                                    size: 18, color: Colors.white24),
                              ],
                            ),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ReaderScreen(
                                    novelTitle: widget.initialTitle,
                                    novelUrl: widget.novelUrl,
                                    sourceId: widget.sourceId,
                                    chapters: allChapters,
                                    initialChapterUrl: ch.url,
                                    coverUrl: widget.initialCoverUrl,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                      childCount: displayChapters.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showDownloadBottomSheet(
    BuildContext context,
    List<ChapterDirectoryItem> allChapters,
    Set<String> downloadedUrls,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _DownloadRangeBottomSheet(
        totalChapters: allChapters.length,
        downloadedUrls: downloadedUrls,
        chapters: allChapters,
        onStartDownload: (start, end) => _startBatchDownload(
          start,
          end,
          allChapters,
          downloadedUrls,
        ),
      ),
    );
  }

  Future<void> _downloadSingleChapter(ChapterDirectoryItem chapter) async {
    try {
      final libraryRepo = ref.read(libraryRepositoryProvider);
      await libraryRepo.downloadChapter(
        sourceId: widget.sourceId,
        novelUrl: widget.novelUrl,
        chapterUrl: chapter.url,
        chapterTitle: chapter.title,
        chapterNumber: chapter.chapterNumber ?? 0.0,
        novelTitle: widget.initialTitle,
        coverUrl: widget.initialCoverUrl,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloaded ${chapter.title}'),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download failed: $e')),
        );
      }
    }
  }

  Future<void> _startBatchDownload(
    int startChapter,
    int endChapter,
    List<ChapterDirectoryItem> allChapters,
    Set<String> downloadedUrls,
  ) async {
    if (_isDownloadingBatch || allChapters.isEmpty) return;

    final startIndex = (startChapter - 1).clamp(0, allChapters.length - 1);
    final endIndex = endChapter.clamp(1, allChapters.length);
    if (startIndex >= endIndex) return;

    final range = allChapters.sublist(startIndex, endIndex);
    final toDownload =
        range.where((c) => !downloadedUrls.contains(c.url)).toList();

    if (toDownload.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'All chapters in selected range are already downloaded!')),
        );
      }
      return;
    }

    setState(() {
      _isDownloadingBatch = true;
      _downloadedCount = 0;
      _downloadTotal = toDownload.length;
      _cancelDownload = false;
    });

    final libraryRepo = ref.read(libraryRepositoryProvider);

    // Concurrency pool with 3 parallel workers
    const concurrency = 3;
    for (var i = 0; i < toDownload.length; i += concurrency) {
      if (_cancelDownload) break;
      final chunkEnd = (i + concurrency < toDownload.length)
          ? i + concurrency
          : toDownload.length;
      final chunk = toDownload.sublist(i, chunkEnd);

      await Future.wait(
        chunk.map((ch) async {
          if (_cancelDownload) return;
          try {
            await libraryRepo.downloadChapter(
              sourceId: widget.sourceId,
              novelUrl: widget.novelUrl,
              chapterUrl: ch.url,
              chapterTitle: ch.title,
              chapterNumber: ch.chapterNumber ?? 0.0,
              novelTitle: widget.initialTitle,
              coverUrl: widget.initialCoverUrl,
            );
          } catch (_) {}
          if (mounted && !_cancelDownload) {
            setState(() => _downloadedCount++);
          }
        }),
      );
    }

    if (mounted) {
      final wasCancelled = _cancelDownload;
      setState(() {
        _isDownloadingBatch = false;
        _cancelDownload = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            wasCancelled
                ? 'Download cancelled. $_downloadedCount chapters downloaded.'
                : 'Downloaded $_downloadedCount chapters offline.',
          ),
          backgroundColor:
              wasCancelled ? Colors.orangeAccent : const Color(0xFF6C63FF),
        ),
      );
    }
  }
}

class _DownloadRangeBottomSheet extends StatefulWidget {
  final int totalChapters;
  final Set<String> downloadedUrls;
  final List<ChapterDirectoryItem> chapters;
  final void Function(int start, int end) onStartDownload;

  const _DownloadRangeBottomSheet({
    required this.totalChapters,
    required this.downloadedUrls,
    required this.chapters,
    required this.onStartDownload,
  });

  @override
  State<_DownloadRangeBottomSheet> createState() =>
      _DownloadRangeBottomSheetState();
}

class _DownloadRangeBottomSheetState extends State<_DownloadRangeBottomSheet> {
  late final TextEditingController _startController;
  late final TextEditingController _endController;
  late final List<ChapterDirectoryItem> _sortedChapters;
  int _startChapter = 1;
  int _endChapter = 1;

  @override
  void initState() {
    super.initState();
    _sortedChapters = widget.chapters;

    final nextUnread = _findNextUnreadChapter();
    _startChapter = nextUnread;
    _endChapter = (nextUnread + 24).clamp(1, widget.totalChapters);
    _startController = TextEditingController(text: '$_startChapter');
    _endController = TextEditingController(text: '$_endChapter');
  }

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  int _findNextUnreadChapter() {
    for (int i = 0; i < _sortedChapters.length; i++) {
      if (!widget.downloadedUrls.contains(_sortedChapters[i].url)) {
        return i + 1;
      }
    }
    return 1;
  }

  void _applyPreset(int count) {
    final nextUnread = _findNextUnreadChapter();
    setState(() {
      _startChapter = nextUnread;
      _endChapter = (nextUnread + count - 1).clamp(1, widget.totalChapters);
      _startController.text = '$_startChapter';
      _endController.text = '$_endChapter';
    });
  }

  void _applyAllUnread() {
    final nextUnread = _findNextUnreadChapter();
    setState(() {
      _startChapter = nextUnread;
      _endChapter = widget.totalChapters;
      _startController.text = '$_startChapter';
      _endController.text = '$_endChapter';
    });
  }

  bool get _validRange => _startChapter >= 1 &&
      _startChapter <= _endChapter && _endChapter <= widget.totalChapters;

  int get _selectedTotal => _validRange ? _endChapter - _startChapter + 1 : 0;

  int get _toDownloadCount {
    if (!_validRange) return 0;
    return widget.chapters
        .getRange(_startChapter - 1, _endChapter)
        .where((chapter) => !widget.downloadedUrls.contains(chapter.url))
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final toDownload = _toDownloadCount;
    final alreadyDownloaded = _selectedTotal - toDownload;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).padding.bottom +
            16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Download Chapters',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                Text(
                  '${widget.totalChapters} Available',
                  style: const TextStyle(fontSize: 12, color: Colors.white54),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Quick Preset Chips
            const Text(
              'QUICK PRESETS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white54,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _PresetChip(label: 'Next 25', onTap: () => _applyPreset(25)),
                  const SizedBox(width: 8),
                  _PresetChip(label: 'Next 50', onTap: () => _applyPreset(50)),
                  const SizedBox(width: 8),
                  _PresetChip(
                      label: 'Next 100', onTap: () => _applyPreset(100)),
                  const SizedBox(width: 8),
                  _PresetChip(label: 'All Unread', onTap: _applyAllUnread),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Range inputs
            const Text(
              'CUSTOM RANGE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white54,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _startController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Start Chapter',
                      labelStyle:
                          const TextStyle(color: Colors.white54, fontSize: 12),
                      filled: true,
                      fillColor: const Color(0xFF141414),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF333333)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF333333)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF6C63FF)),
                      ),
                    ),
                    onChanged: (v) => setState(() {
                      _startChapter = int.tryParse(v) ?? 0;
                    }),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.0),
                  child: Text('to',
                      style: TextStyle(color: Colors.white54, fontSize: 14)),
                ),
                Expanded(
                  child: TextField(
                    controller: _endController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'End Chapter',
                      labelStyle:
                          const TextStyle(color: Colors.white54, fontSize: 12),
                      filled: true,
                      fillColor: const Color(0xFF141414),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF333333)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF333333)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF6C63FF)),
                      ),
                    ),
                    onChanged: (v) => setState(() {
                      _endChapter = int.tryParse(v) ?? 0;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Summary Info Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF141414),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF262626)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 16, color: Color(0xFF6C63FF)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Selected: $_selectedTotal chapters • $toDownload new to download • $alreadyDownloaded cached',
                      style:
                          const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Start Download Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.download),
                label: Text(
                  !_validRange
                      ? 'Enter a range from 1 to ${widget.totalChapters}'
                      : toDownload > 0
                      ? 'Download $toDownload Chapters'
                      : 'All Selected Chapters Downloaded',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
                onPressed: toDownload > 0
                    ? () {
                        Navigator.of(context).pop();
                        widget.onStartDownload(_startChapter, _endChapter);
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PresetChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFF262626),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF383838)),
        ),
        child: Text(
          label,
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
