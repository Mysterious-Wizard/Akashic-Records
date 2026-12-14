import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database.dart';
import '../../core/models/chapter_directory_item.dart';
import '../../core/widgets/app_error_widget.dart';
import '../../core/widgets/cloudflare_dialog.dart';
import '../novel_detail/novel_detail_screen.dart';
import '../reader/reader_screen.dart';
import 'library_repository.dart';

enum LibraryFilter { all, inProgress, downloaded }

final libraryFilterProvider =
    StateProvider<LibraryFilter>((ref) => LibraryFilter.all);

class LibraryScreen extends ConsumerWidget {
  final VoidCallback onDiscoverPressed;

  const LibraryScreen({super.key, required this.onDiscoverPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final novelsAsync = ref.watch(libraryNovelsProvider);
    final ongoingAsync = ref.watch(ongoingReadingStreamProvider);
    final activeFilter = ref.watch(libraryFilterProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        title: const Text(
          'Bookshelf',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_sync, color: Color(0xFF6C63FF)),
            tooltip: 'Configure Backend URL',
            onPressed: () => showCloudflareConfigDialog(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Filter Chips Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: const Color(0xFF0A0A0A),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All',
                    selected: activeFilter == LibraryFilter.all,
                    onSelected: () => ref
                        .read(libraryFilterProvider.notifier)
                        .state = LibraryFilter.all,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'In Progress',
                    selected: activeFilter == LibraryFilter.inProgress,
                    onSelected: () => ref
                        .read(libraryFilterProvider.notifier)
                        .state = LibraryFilter.inProgress,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Downloaded',
                    selected: activeFilter == LibraryFilter.downloaded,
                    onSelected: () => ref
                        .read(libraryFilterProvider.notifier)
                        .state = LibraryFilter.downloaded,
                  ),
                ],
              ),
            ),
          ),

          // Main Bookshelf Content
          Expanded(
            child: novelsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
              ),
              error: (err, stack) => AppErrorWidget(
                error: err,
                stackTrace: stack,
                onRetry: () => ref.refresh(libraryNovelsProvider),
              ),
              data: (novels) {
                // If In Progress filter is selected, render Ongoing Reading view
                if (activeFilter == LibraryFilter.inProgress) {
                  return ongoingAsync.when(
                    loading: () => const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF6C63FF)),
                    ),
                    error: (err, stack) => AppErrorWidget(
                      error: err,
                      stackTrace: stack,
                      onRetry: () => ref.refresh(ongoingReadingStreamProvider),
                    ),
                    data: (ongoingList) {
                      if (ongoingList.isEmpty) {
                        return _EmptyInProgressView(
                          onDiscoverPressed: onDiscoverPressed,
                        );
                      }
                      return _OngoingReadingListView(
                        ongoingList: ongoingList,
                        onDiscoverPressed: onDiscoverPressed,
                      );
                    },
                  );
                }

                // Filter novels based on active filter
                final filtered = novels.where((n) {
                  switch (activeFilter) {
                    case LibraryFilter.downloaded:
                      return n.isDownloaded;
                    case LibraryFilter.all:
                    case LibraryFilter.inProgress:
                      return true;
                  }
                }).toList();

                final ongoingList =
                    ongoingAsync.value ?? <ReadingProgressData>[];

                // If no novels in this filter, handle empty state with banner visibility preservation
                if (filtered.isEmpty) {
                  if (activeFilter == LibraryFilter.all &&
                      ongoingList.isNotEmpty) {
                    // Fix banner visibility: preserve continue reading banner when progress exists
                    return CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: _ContinueReadingHeaderSection(
                            ongoingList: ongoingList,
                          ),
                        ),
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyLibraryView(
                            isDownloadedFilter: false,
                            onDiscoverPressed: onDiscoverPressed,
                          ),
                        ),
                      ],
                    );
                  }
                  return _EmptyLibraryView(
                    isDownloadedFilter:
                        activeFilter == LibraryFilter.downloaded,
                    onDiscoverPressed: onDiscoverPressed,
                  );
                }

                return CustomScrollView(
                  slivers: [
                    // Continue Reading Section on 'All' tab if progress records exist
                    if (activeFilter == LibraryFilter.all &&
                        ongoingList.isNotEmpty)
                      SliverToBoxAdapter(
                        child: _ContinueReadingHeaderSection(
                          ongoingList: ongoingList,
                        ),
                      ),

                    // Novels Grid (Union of Saved & Downloaded, deduplicated)
                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.62,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 16,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final novel = filtered[index];
                            return _NovelCard(
                              novel: novel,
                            );
                          },
                          childCount: filtered.length,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : Colors.white60,
          fontSize: 12,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: const Color(0xFF6C63FF),
      backgroundColor: const Color(0xFF1E1E1E),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}

class _ContinueReadingHeaderSection extends ConsumerWidget {
  final List<ReadingProgressData> ongoingList;

  const _ContinueReadingHeaderSection({required this.ongoingList});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Icon(Icons.history, size: 18, color: Color(0xFF6C63FF)),
              SizedBox(width: 8),
              Text(
                'Continue Reading',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: ongoingList.length,
            itemBuilder: (context, index) {
              final item = ongoingList[index];
              return _OngoingMiniCard(progress: item);
            },
          ),
        ),
        const Divider(color: Color(0xFF1E1E1E), height: 20),
      ],
    );
  }
}

class _OngoingMiniCard extends ConsumerWidget {
  final ReadingProgressData progress;

  const _OngoingMiniCard({required this.progress});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: 250,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: const Color(0xFF161616),
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openProgress(context, ref, progress),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFF242424),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child:
                      progress.coverUrl != null && progress.coverUrl!.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: CachedNetworkImage(
                                imageUrl: progress.coverUrl!,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => const Icon(
                                    Icons.auto_stories,
                                    size: 24,
                                    color: Colors.white38),
                              ),
                            )
                          : const Icon(Icons.auto_stories,
                              size: 24, color: Colors.white38),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        progress.novelTitle.isNotEmpty
                            ? progress.novelTitle
                            : 'Novel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        progress.chapterTitle ??
                            'Chapter ${progress.chapterNumber?.toStringAsFixed(0) ?? '?'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF81C784),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        progress.sourceId.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 9,
                          color: Colors.white38,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OngoingReadingListView extends ConsumerWidget {
  final List<ReadingProgressData> ongoingList;
  final VoidCallback onDiscoverPressed;

  const _OngoingReadingListView({
    required this.ongoingList,
    required this.onDiscoverPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: ongoingList.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = ongoingList[index];
        return Card(
          color: const Color(0xFF141414),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: Color(0xFF262626)),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            leading: Container(
              width: 44,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF242424),
                borderRadius: BorderRadius.circular(6),
              ),
              child: item.coverUrl != null && item.coverUrl!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: CachedNetworkImage(
                        imageUrl: item.coverUrl!,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => const Icon(
                            Icons.auto_stories,
                            size: 20,
                            color: Colors.white38),
                      ),
                    )
                  : const Icon(Icons.auto_stories,
                      size: 20, color: Colors.white38),
            ),
            title: Text(
              item.novelTitle.isNotEmpty ? item.novelTitle : 'Novel',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.white),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  item.chapterTitle ??
                      'Chapter ${item.chapterNumber?.toStringAsFixed(0) ?? '?'}',
                  style:
                      const TextStyle(fontSize: 12, color: Color(0xFF81C784)),
                ),
                const SizedBox(height: 2),
                Text(
                  'Source: ${item.sourceId.toUpperCase()}',
                  style: const TextStyle(fontSize: 10, color: Colors.white38),
                ),
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios,
                size: 14, color: Colors.white54),
            onTap: () => _openProgress(context, ref, item),
          ),
        );
      },
    );
  }
}

Future<void> _openProgress(
  BuildContext context,
  WidgetRef ref,
  ReadingProgressData progress,
) async {
  final libraryRepo = ref.read(libraryRepositoryProvider);
  final downloaded = await libraryRepo.getDownloadedChapters(progress.novelUrl);

  if (downloaded.isNotEmpty) {
    // Sort deterministically
    downloaded.sort((a, b) {
      final nComp = a.chapterNumber.compareTo(b.chapterNumber);
      if (nComp != 0) return nComp;
      final uComp = a.chapterUrl.compareTo(b.chapterUrl);
      if (uComp != 0) return uComp;
      return a.downloadedAt.compareTo(b.downloadedAt);
    });

    final chapters = downloaded
        .map(
          (d) => ChapterDirectoryItem(
            id: d.chapterUrl,
            title: d.chapterTitle,
            url: d.chapterUrl,
            chapterNumber: d.chapterNumber,
          ),
        )
        .toList();

    // Check if the saved chapter is downloaded
    final hasSavedChapter = chapters.any((c) => c.url == progress.chapterUrl);

    if (hasSavedChapter) {
      if (!context.mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ReaderScreen(
            novelTitle: progress.novelTitle,
            novelUrl: progress.novelUrl,
            sourceId: progress.sourceId,
            chapters: chapters,
            initialChapterUrl: progress.chapterUrl,
            isLocalMode: true,
            initialParagraphIndex: progress.paragraphIndex,
            initialParagraphOffset: progress.paragraphOffset,
            initialScrollOffset: progress.scrollOffset,
            coverUrl: progress.coverUrl,
          ),
        ),
      );
      return;
    }
  }

  // Not downloaded or chapter missing: show recovery dialog, NEVER silently delete progress
  if (!context.mounted) return;
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E),
      title: const Text('Chapter Not Downloaded'),
      content: Text(
        'The last read chapter for "${progress.novelTitle}" is not downloaded locally. Would you like to open novel details online?',
        style: const TextStyle(color: Colors.white70),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel', style: TextStyle(color: Colors.white60)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6C63FF),
          ),
          onPressed: () {
            final meta = libraryRepo.getCachedNovelMetadata(
                progress.sourceId, progress.novelUrl);
            final fallbackCover = progress.coverUrl != null &&
                    progress.coverUrl!.isNotEmpty
                ? progress.coverUrl
                : meta?.coverUrl;

            Navigator.of(ctx).pop();
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => NovelDetailScreen(
                  novelUrl: progress.novelUrl,
                  sourceId: progress.sourceId,
                  initialTitle: progress.novelTitle,
                  initialCoverUrl: fallbackCover,
                ),
              ),
            );
          },
          child:
              const Text('Open Online', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}

class _NovelCard extends ConsumerWidget {
  final LibraryNovelItem novel;

  const _NovelCard({required this.novel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDownloaded = novel.isDownloaded;

    return InkWell(
      onTap: () async {
        final libraryRepo = ref.read(libraryRepositoryProvider);
        final downloaded =
            await libraryRepo.getDownloadedChapters(novel.novelUrl);

        if (downloaded.isNotEmpty) {
          // Sort deterministically: chapterNumber asc, chapterUrl asc, downloadedAt asc
          downloaded.sort((a, b) {
            final nComp = a.chapterNumber.compareTo(b.chapterNumber);
            if (nComp != 0) return nComp;
            final uComp = a.chapterUrl.compareTo(b.chapterUrl);
            if (uComp != 0) return uComp;
            return a.downloadedAt.compareTo(b.downloadedAt);
          });

          final chapters = downloaded
              .map(
                (d) => ChapterDirectoryItem(
                  id: d.chapterUrl,
                  title: d.chapterTitle,
                  url: d.chapterUrl,
                  chapterNumber: d.chapterNumber,
                ),
              )
              .toList();

          // Check if reading progress exists for this novel
          final progress = await libraryRepo.getReadingProgress(
            sourceId: novel.sourceId,
            novelUrl: novel.novelUrl,
          );

          String targetChapterUrl = chapters.first.url;
          double initialOffset = 0.0;
          int initialPara = 0;

          if (progress != null &&
              chapters.any((c) => c.url == progress.chapterUrl)) {
            targetChapterUrl = progress.chapterUrl;
            initialOffset = progress.scrollOffset;
            initialPara = progress.paragraphIndex;
          }

          if (!context.mounted) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ReaderScreen(
                novelTitle: novel.title,
                novelUrl: novel.novelUrl,
                sourceId: novel.sourceId,
                chapters: chapters,
                initialChapterUrl: targetChapterUrl,
                isLocalMode: true,
                initialScrollOffset: initialOffset,
                initialParagraphIndex: initialPara,
                coverUrl: novel.coverUrl,
              ),
            ),
          );
        } else {
          if (!context.mounted) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => NovelDetailScreen(
                novelUrl: novel.novelUrl,
                sourceId: novel.sourceId,
                initialTitle: novel.title,
                initialCoverUrl: novel.coverUrl,
              ),
            ),
          );
        }
      },
      onLongPress: () {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            title: Text(novel.isSaved ? 'Remove Novel' : 'Delete Downloads'),
            content: Text(novel.isSaved
                ? 'Remove "${novel.title}" from your library?'
                : 'Delete downloaded chapters for "${novel.title}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel',
                    style: TextStyle(color: Colors.white60)),
              ),
              ElevatedButton(
                style:
                    ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                onPressed: () async {
                  if (novel.isSaved) {
                    await ref
                        .read(libraryRepositoryProvider)
                        .removeNovel(novel.id);
                  } else {
                    await ref
                        .read(libraryRepositoryProvider)
                        .deleteDownloadedChaptersForNovel(novel.novelUrl);
                  }
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: Text(novel.isSaved ? 'Remove' : 'Delete',
                    style: const TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF141414),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF262626)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Cover Image with Gradient Overlay
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  novel.coverUrl != null && novel.coverUrl!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: novel.coverUrl!,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) =>
                              _DefaultCover(title: novel.title),
                        )
                      : _DefaultCover(title: novel.title),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.7),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                            color:
                                const Color(0xFF6C63FF).withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        novel.sourceId.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFB39DDB),
                        ),
                      ),
                    ),
                  ),
                  if (isDownloaded)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF2E7D32).withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.download_done,
                                size: 10, color: Colors.white),
                            SizedBox(width: 3),
                            Text(
                              'SAVED',
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Title & Progress
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      novel.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      novel.lastReadChapterIndex != null
                          ? 'Ch. ${novel.lastReadChapterIndex!.toStringAsFixed(0)} / ${novel.totalChapters > 0 ? novel.totalChapters : '?'}'
                          : novel.totalChapters > 0
                              ? '${novel.totalChapters} Chapters'
                              : novel.downloadedCount > 0
                                  ? '${novel.downloadedCount} Downloaded'
                                  : '0 Chapters',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF81C784),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DefaultCover extends StatelessWidget {
  final String title;

  const _DefaultCover({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF222222),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(Icons.book,
              size: 40, color: Colors.white.withValues(alpha: 0.3)),
        ),
      ),
    );
  }
}

class _EmptyInProgressView extends StatelessWidget {
  final VoidCallback onDiscoverPressed;

  const _EmptyInProgressView({required this.onDiscoverPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF161616),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF2A2A2A)),
              ),
              child:
                  const Icon(Icons.history, size: 64, color: Color(0xFF6C63FF)),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Ongoing Reading',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Novels you read will appear here with your saved position, even offline.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.white60),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: onDiscoverPressed,
              icon: const Icon(Icons.search),
              label: const Text('Discover Novels'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyLibraryView extends StatelessWidget {
  final bool isDownloadedFilter;
  final VoidCallback onDiscoverPressed;

  const _EmptyLibraryView({
    required this.isDownloadedFilter,
    required this.onDiscoverPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF161616),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF2A2A2A)),
              ),
              child: Icon(
                isDownloadedFilter ? Icons.download_done : Icons.auto_stories,
                size: 64,
                color: const Color(0xFF6C63FF),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isDownloadedFilter
                  ? 'No Downloaded Novels'
                  : 'Your Bookshelf is Empty',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              isDownloadedFilter
                  ? 'Download chapters from novel details to read them completely offline.'
                  : 'Search and bookmark web novels from NovelFull, RoyalRoad, WuxiaWorld, and more.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.white60),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: onDiscoverPressed,
              icon: const Icon(Icons.search),
              label: const Text('Discover Novels'),
            ),
          ],
        ),
      ),
    );
  }
}
