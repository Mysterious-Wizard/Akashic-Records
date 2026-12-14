import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/novel_search_result.dart';
import '../../core/widgets/app_error_widget.dart';
import '../../core/widgets/cloudflare_dialog.dart';
import '../novel_detail/novel_detail_screen.dart';
import '../novel_detail/novel_repository.dart';

const List<Map<String, String>> kSources = [
  {'id': 'all', 'name': 'All Sources'},
  {'id': 'readnovelfull', 'name': 'ReadNovelFull'},
  {'id': 'novelbuddy', 'name': 'NovelBuddy'},
  {'id': 'novelfull', 'name': 'NovelFull'},
  {'id': 'novelfire', 'name': 'NovelFire / NovelPhoenix'},
  {'id': 'freewebnovel', 'name': 'FreeWebNovel'},
  {'id': 'wuxiaworld', 'name': 'WuxiaWorld'},
  {'id': 'royalroad', 'name': 'RoyalRoad'},
  {'id': 'novelbin', 'name': 'NovelBin (experimental)'},
];

final selectedSourceProvider = StateProvider<String>((ref) => 'all');
final _refreshTarget =
    StateProvider.autoDispose<(String, String, int)?>((ref) => null);
final searchQueryProvider = StateProvider<String>((ref) => '');

class SearchBatch {
  final SearchResponse response;
  final List<String> unavailable;
  const SearchBatch(this.response, [this.unavailable = const []]);
  int get total => response.total;
}

final searchResultsProvider =
    StreamProvider.autoDispose<SearchBatch?>((ref) async* {
  final query = ref.watch(searchQueryProvider).trim();
  final source = ref.watch(selectedSourceProvider);
  final refresh = ref.watch(_refreshTarget);
  final force = refresh?.$1 == query && refresh?.$2 == source;
  if (query.isEmpty) {
    yield null;
    return;
  }

  final repo = ref.watch(novelRepositoryProvider);

  if (source != 'all') {
    final response =
        await repo.searchNovels(query, source: source, forceRefresh: force);
    yield SearchBatch(response);
    return;
  }

  final combinedResults = <NovelSearchResult>[];
  final seen = <(String, String)>{};
  final controller = StreamController<SearchBatch>();
  final unavailable = <String>[];
  ref.onDispose(controller.close);
  Object? firstError;
  StackTrace? firstStack;
  var allCached = true;

  void publish() {
    controller.add(SearchBatch(
        SearchResponse(
          query: query,
          total: combinedResults.length,
          results: List.unmodifiable(combinedResults),
          fromCache: allCached,
        ),
        List.unmodifiable(unavailable)));
  }

  Future<void> searchSource(String id) async {
    try {
      final response =
          await repo.searchNovels(query, source: id, forceRefresh: force);
      if (controller.isClosed) return;
      allCached = allCached && response.fromCache;
      final previousCount = combinedResults.length;
      for (final novel in response.results) {
        if (seen.add((novel.sourceId, novel.url))) combinedResults.add(novel);
      }
      if (combinedResults.length > previousCount) publish();
    } catch (error, stack) {
      unavailable.add(kSources.firstWhere((item) => item['id'] == id)['name']!);
      firstError ??= error;
      firstStack ??= stack;
    }
  }

  final searches =
      kSources.where((s) => s['id'] != 'all' && s['id'] != 'novelbin');
  unawaited(Future.wait(searches.map((s) => searchSource(s['id']!))).then((_) {
    if (controller.isClosed) return;
    if (firstError != null && unavailable.length == searches.length) {
      controller.addError(firstError!, firstStack);
    } else if (combinedResults.isEmpty || unavailable.isNotEmpty) {
      publish();
    }
    controller.close();
  }));

  yield* controller.stream;
});

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _searchController;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: ref.read(searchQueryProvider));
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      ref.read(searchQueryProvider.notifier).state = value;
    });
  }

  Future<void> _refresh() async {
    final query = ref.read(searchQueryProvider).trim();
    if (query.isEmpty) return;

    final target = ref.read(_refreshTarget.notifier);
    target.state =
        (query, ref.read(selectedSourceProvider), (target.state?.$3 ?? 0) + 1);
    try {
      await ref.read(searchResultsProvider.future);
    } catch (_) {
      // The provider displays failures in the results area.
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchAsync = ref.watch(searchResultsProvider);
    final selectedSource = ref.watch(selectedSourceProvider);
    final currentQuery = ref.watch(searchQueryProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        title: const Text(
          'Global Search',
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
        children: [
          // Sticky Search Bar
          Container(
            color: const Color(0xFF121212),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              decoration: InputDecoration(
                hintText: 'Search novels by title or author...',
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF6C63FF)),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white54),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(searchQueryProvider.notifier).state = '';
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFF1F1F1F),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Source Filter Chips
          Container(
            color: const Color(0xFF0A0A0A),
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: kSources.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final src = kSources[index];
                final isSelected = selectedSource == src['id'];
                return ChoiceChip(
                  label: Text(
                    src['name']!,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white60,
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (_) {
                    ref.read(selectedSourceProvider.notifier).state =
                        src['id']!;
                  },
                  selectedColor: const Color(0xFF6C63FF),
                  backgroundColor: const Color(0xFF1E1E1E),
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                );
              },
            ),
          ),

          // Results / States
          Expanded(
            child: currentQuery.trim().isEmpty
                ? const _SearchEmptyPrompt()
                : searchAsync.when(
                    loading: () => const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF6C63FF)),
                    ),
                    error: (err, stack) => AppErrorWidget(
                      error: err,
                      stackTrace: stack,
                      onRetry: () => ref.invalidate(searchResultsProvider),
                      onConfigureBackend: () =>
                          showCloudflareConfigDialog(context),
                    ),
                    data: (batch) {
                      final response = batch?.response;
                      final unavailable =
                          batch?.unavailable ?? const <String>[];
                      final notice = Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: Text('Unavailable: ${unavailable.join(", ")}',
                            style: const TextStyle(
                                color: Colors.orangeAccent, fontSize: 12)),
                      );
                      if (response == null || response.results.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (unavailable.isNotEmpty) notice,
                              const Icon(Icons.search_off,
                                  size: 54, color: Colors.white30),
                              const SizedBox(height: 12),
                              Text(
                                'No novels found for "${currentQuery.trim()}"',
                                style: const TextStyle(
                                    color: Colors.white60, fontSize: 15),
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(children: [
                        if (unavailable.isNotEmpty) notice,
                        Expanded(
                            child: RefreshIndicator(
                          color: const Color(0xFF6C63FF),
                          onRefresh: _refresh,
                          child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: response.results.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final novel = response.results[index];
                              return _SearchResultTile(
                                novel: novel,
                                fromCache: response.fromCache,
                                elapsedMs: response.elapsedMs,
                              );
                            },
                          ),
                        ))
                      ]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  final NovelSearchResult novel;
  final bool fromCache;
  final double elapsedMs;

  const _SearchResultTile({
    required this.novel,
    required this.fromCache,
    required this.elapsedMs,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => NovelDetailScreen(
              novelUrl: novel.url,
              sourceId: novel.sourceId,
              initialTitle: novel.title,
              initialCoverUrl: novel.coverUrl,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF141414),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF262626)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 60,
                height: 85,
                child: novel.coverUrl != null && novel.coverUrl!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: novel.coverUrl!,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          color: const Color(0xFF242424),
                          child: const Icon(Icons.book, color: Colors.white24),
                        ),
                      )
                    : Container(
                        color: const Color(0xFF242424),
                        child: const Icon(Icons.book, color: Colors.white24),
                      ),
              ),
            ),
            const SizedBox(width: 14),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    novel.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF222222),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                              color: const Color(0xFF6C63FF)
                                  .withValues(alpha: 0.5)),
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
                      if (fromCache) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF1B5E20).withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: const Color(0xFF81C784)
                                    .withValues(alpha: 0.6)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.bolt,
                                  size: 11, color: Color(0xFF81C784)),
                              SizedBox(width: 2),
                              Text(
                                'Cache Hit (<5ms)',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF81C784),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (novel.latestChapter != null &&
                      novel.latestChapter!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Latest: ${novel.latestChapter}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11.5, color: Colors.white54),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white30),
          ],
        ),
      ),
    );
  }
}

class _SearchEmptyPrompt extends StatelessWidget {
  const _SearchEmptyPrompt();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.manage_search, size: 64, color: Colors.white24),
          SizedBox(height: 14),
          Text(
            'Type to search across registered sources',
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
