import '../../core/models/chapter_order.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../core/models/chapter_directory_item.dart';
import '../../core/models/standardized_chapter.dart';
import '../../core/theme/reader_theme.dart';
import '../../core/widgets/app_error_widget.dart';
import '../library/library_repository.dart';
import 'chapter_prefetch_manager.dart';

class LoadedChapterState {
  final ChapterDirectoryItem directoryItem;
  final StandardizedChapter chapter;

  LoadedChapterState({
    required this.directoryItem,
    required this.chapter,
  });
}

class ReaderScreen extends ConsumerStatefulWidget {
  final String novelTitle;
  final String novelUrl;
  final String sourceId;
  final List<ChapterDirectoryItem> chapters;
  final String initialChapterUrl;
  final bool isLocalMode;
  final int initialParagraphIndex;
  final int initialParagraphOffset;
  final double initialScrollOffset;
  final String? coverUrl;

  const ReaderScreen({
    super.key,
    required this.novelTitle,
    required this.novelUrl,
    required this.sourceId,
    required this.chapters,
    required this.initialChapterUrl,
    this.isLocalMode = false,
    this.initialParagraphIndex = 0,
    this.initialParagraphOffset = 0,
    this.initialScrollOffset = 0.0,
    this.coverUrl,
  });

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen>
    with WidgetsBindingObserver {
  late final List<ChapterDirectoryItem> _directory = orderedChapters(widget.chapters);
  final ScrollController _scrollController = ScrollController();
  final List<LoadedChapterState> _loadedChapters = [];
  final Map<String, GlobalKey> _chapterKeys = {};
  int _currentVisibleIndex = 0;
  bool _isLoadingInitial = true;
  bool _isLoadingNext = false;
  Object? _initialError;
  StackTrace? _initialStackTrace;
  bool _showHud = true;

  static const MethodChannel _volumeChannel =
      MethodChannel('akashic.records/volume_buttons');
  Timer? _saveProgressTimer;
  late final ChapterPrefetchManager _prefetchManager;
  bool _replacingReader = false;

  ChapterDirectoryItem? get _currentVisibleChapter {
    if (_loadedChapters.isEmpty) return null;
    final safeIdx = _currentVisibleIndex.clamp(0, _loadedChapters.length - 1);
    return _loadedChapters[safeIdx].directoryItem;
  }

  bool get _hasPreviousChapter {
    final current = _currentVisibleChapter;
    if (current == null) return false;
    final idx = _directory.indexWhere((c) => c.url == current.url);
    return idx > 0;
  }

  bool get _hasNextChapter {
    final current = _currentVisibleChapter;
    if (current == null) return false;
    final idx = _directory.indexWhere((c) => c.url == current.url);
    return idx >= 0 && idx < _directory.length - 1;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _prefetchManager = ref.read(chapterPrefetchManagerProvider);
    _prefetchManager.setNovel(
          sourceId: widget.sourceId,
          novelUrl: widget.novelUrl,
        );
    _loadInitialChapter();
    _scrollController.addListener(_onScroll);
    _initHardwareControls();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _flushReadingProgress();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _saveProgressTimer?.cancel();
    if (!_replacingReader) {
      _updateVolumeInterception(false);
      _prefetchManager.reset();
      WakelockPlus.disable();
    }
    _scrollController.dispose();
    super.dispose();
  }

  void _initHardwareControls() {
    final settings = ref.read(readerSettingsProvider);
    if (settings.keepScreenOn) {
      try {
        WakelockPlus.enable();
      } catch (_) {}
    }

    _updateVolumeInterception(settings.volumeNavigation);
  }

  Future<void> _updateVolumeInterception(bool enabled) async {
    _volumeChannel.setMethodCallHandler(enabled ? _handleNativeVolumeButton : null);
    try {
      await _volumeChannel.invokeMethod('setVolumeInterception', {'enabled': enabled});
    } on MissingPluginException {
      // Hardware button interception is Android-only.
    }
  }

  Future<void> _handleNativeVolumeButton(MethodCall call) async {
    if (!mounted || !_scrollController.hasClients) return;
    if (call.method == 'onVolumeButton') {
      final direction = call.arguments as String?;
      final viewportHeight = MediaQuery.of(context).size.height;
      if (direction == 'up') {
        // Volume Up -> Scroll Up
        _scrollController.animateTo(
          (_scrollController.offset - (viewportHeight * 0.8))
              .clamp(0.0, _scrollController.position.maxScrollExtent),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      } else if (direction == 'down') {
        // Volume Down -> Scroll Down
        _scrollController.animateTo(
          (_scrollController.offset + (viewportHeight * 0.8))
              .clamp(0.0, _scrollController.position.maxScrollExtent),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    }
  }

  Future<void> _loadInitialChapter() async {
    setState(() {
      _isLoadingInitial = true;
      _initialError = null;
      _initialStackTrace = null;
      _currentVisibleIndex = 0;
    });

    try {
      final item = _directory.firstWhere(
        (c) => c.url == widget.initialChapterUrl,
        orElse: () => _directory.first,
      );

      final prefetchManager = ref.read(chapterPrefetchManagerProvider);
      final content = await prefetchManager.getOrFetchChapter(
        item: item,
        novelTitle: widget.novelTitle,
        isLocalMode: widget.isLocalMode,
      );

      if (mounted) {
        setState(() {
          addLinkedChapter(_directory, item, content.nextChapterUrl,
              offline: widget.isLocalMode);
          _loadedChapters.clear();
          _loadedChapters
              .add(LoadedChapterState(directoryItem: item, chapter: content));
          _isLoadingInitial = false;
        });

        _afterChapterLayout(restore: item.url == widget.initialChapterUrl);

        // Prefetch next 3 chapters in background as soon as requested chapter arrives
        prefetchManager.prefetchNextChapters(
          chapters: _directory,
          currentChapterUrl: item.url,
          novelTitle: widget.novelTitle,
          isLocalMode: widget.isLocalMode,
          count: 3,
        );

        _scheduleProgressSync();
      }
    } catch (e, st) {
      if (mounted) {
        setState(() {
          _isLoadingInitial = false;
          _initialError = e;
          _initialStackTrace = st;
        });
      }
    }
  }

  void _afterChapterLayout({bool restore = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _replacingReader || !_scrollController.hasClients) return;
      final max = _scrollController.position.maxScrollExtent;
      if (restore && widget.initialScrollOffset > 0 && max > 0) {
        _scrollController.jumpTo(widget.initialScrollOffset.clamp(0.0, max));
      }
      // A short chapter cannot generate the scroll event that normally appends the next.
      if (max == 0) _loadNextChapter(fillingViewport: true);
    });
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_replacingReader) _updateVisibleChapter();
      });

      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;
      // Seamlessly prefetch & append when within 800px of bottom for continuous infinite scroll
      if (maxScroll - currentScroll <= 800 && !_isLoadingNext) {
        _loadNextChapter();
      }

      _scheduleProgressSync();
    }
  }

  void _updateVisibleChapter() {
    if (_loadedChapters.isEmpty) return;
    if (_loadedChapters.length == 1) {
      if (_currentVisibleIndex != 0) {
        setState(() => _currentVisibleIndex = 0);
      }
      return;
    }

    final readingLineY = MediaQuery.of(context).padding.top + 70;
    int detectedIndex = 0;

    for (int i = 0; i < _loadedChapters.length; i++) {
      final key = _chapterKeys[_loadedChapters[i].directoryItem.url];
      final ctx = key?.currentContext;
      if (ctx != null) {
        final box = ctx.findRenderObject() as RenderBox?;
        if (box != null && box.hasSize) {
          final top = box.localToGlobal(Offset.zero).dy;
          final bottom = top + box.size.height;
          if (top <= readingLineY && bottom > readingLineY) {
            detectedIndex = i;
            break;
          } else if (top > readingLineY) {
            if (i > 0) detectedIndex = i - 1;
            break;
          } else {
            detectedIndex = i;
          }
        }
      }
    }

    if (_currentVisibleIndex != detectedIndex) {
      setState(() {
        _currentVisibleIndex = detectedIndex;
      });
    }
  }

  void _scheduleProgressSync() {
    _saveProgressTimer?.cancel();
    _saveProgressTimer = Timer(const Duration(milliseconds: 800), () {
      _syncReadingProgress();
    });
  }

  void _flushReadingProgress() {
    _saveProgressTimer?.cancel();
    _syncReadingProgress();
  }

  void _syncReadingProgress() {
    if (_loadedChapters.isEmpty) return;
    if (_replacingReader || !_scrollController.hasClients) return;
    final currentChapter = _currentVisibleChapter;
    if (currentChapter == null) return;

    // A resumed chapter opens on its own, without preceding chapters or dividers.
    final title = _chapterKeys[currentChapter.url]?.currentContext?.findRenderObject();
    if (title is! RenderBox || !title.attached || !title.hasSize) return;
    final topPadding = MediaQuery.paddingOf(context).top + 50;
    final offset = (topPadding - title.localToGlobal(Offset.zero).dy)
        .clamp(0.0, double.infinity);
    var pIndex = 0;
    var paragraphOffset = 0;
    final column = title.parent;
    if (column is RenderFlex) {
      // The title and its spacer precede the paragraph widgets.
      final spacer = column.childAfter(title);
      var paragraph = spacer == null ? null : column.childAfter(spacer);
      for (var index = 0; paragraph != null; index++) {
        final distance = topPadding - paragraph.localToGlobal(Offset.zero).dy;
        if (distance < 0) break;
        pIndex = index;
        paragraphOffset = distance.round();
        paragraph = column.childAfter(paragraph);
      }
    }

    ref.read(libraryRepositoryProvider).saveReadingProgress(
        sourceId: widget.sourceId,
        novelUrl: widget.novelUrl,
        novelTitle: widget.novelTitle,
        coverUrl: widget.coverUrl,
        chapterUrl: currentChapter.url,
        chapterTitle: currentChapter.title,
        chapterNumber: currentChapter.chapterNumber,
        paragraphIndex: pIndex,
        paragraphOffset: paragraphOffset,
        scrollOffset: offset,
        lastReadAt: DateTime.now(),
    ).catchError((Object error) {
      debugPrint('Could not save reading progress: ${error.runtimeType}');
    });
  }

  Future<void> _loadNextChapter({bool fillingViewport = false}) async {
    if (_isLoadingNext || _loadedChapters.isEmpty) return;

    final lastLoaded = _loadedChapters.last;
    final currentIndex = _directory
        .indexWhere((c) => c.url == lastLoaded.directoryItem.url);
    if (currentIndex == -1 || currentIndex >= _directory.length - 1) {
      return; // Reached end of available chapters
    }

    final nextItem = _directory[currentIndex + 1];

    setState(() => _isLoadingNext = true);

    try {
      final prefetchManager = ref.read(chapterPrefetchManagerProvider);
      final nextContent = await prefetchManager.getOrFetchChapter(
        item: nextItem,
        novelTitle: widget.novelTitle,
        isLocalMode: widget.isLocalMode,
      );

      if (mounted) {
        setState(() {
          addLinkedChapter(_directory, nextItem, nextContent.nextChapterUrl,
              offline: widget.isLocalMode);
          _loadedChapters.add(
            LoadedChapterState(directoryItem: nextItem, chapter: nextContent),
          );
          _isLoadingNext = false;
        });

        _afterChapterLayout();
        // Maintain next 3 chapters prefetch window ahead
        prefetchManager.prefetchNextChapters(
          chapters: _directory,
          currentChapterUrl: nextItem.url,
          novelTitle: widget.novelTitle,
          isLocalMode: widget.isLocalMode,
          count: 3,
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingNext = false);
        if (!widget.isLocalMode && !_replacingReader) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('Next chapter could not be loaded.'),
            action: SnackBarAction(label: 'Retry', onPressed: () {
              if(mounted) _loadNextChapter();
            }),
          ));
        }
        if (widget.isLocalMode && !fillingViewport) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF262626),
              content: Text(
                'Next chapter (${nextItem.title}) is not downloaded.',
                style: const TextStyle(color: Colors.white),
              ),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }

  void _toggleHud() {
    setState(() => _showHud = !_showHud);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ReaderSettings>(readerSettingsProvider, (previous, next) {
      if (previous?.volumeNavigation != next.volumeNavigation) {
        _updateVolumeInterception(next.volumeNavigation);
      }
    });

    final settings = ref.watch(readerSettingsProvider);
    final palette = settings.palette;
    final textStyle = settings.getTextStyle();

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        _flushReadingProgress();
      },
      child: Scaffold(
        backgroundColor: palette.backgroundColor,
        body: Stack(
          children: [
            // Reader Content Canvas
            if (_isLoadingInitial)
              const Center(
                child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
              )
            else if (_initialError != null)
              AppErrorWidget(
                error: _initialError,
                stackTrace: _initialStackTrace,
                onRetry: _loadInitialChapter,
                onGoBack: () => Navigator.of(context).pop(),
                onRemoveCorruptChapter: () async {
                  await ref
                      .read(libraryRepositoryProvider)
                      .deleteDownloadedChapter(widget.initialChapterUrl);
                  if (context.mounted) Navigator.of(context).pop();
                },
              )
            else
              GestureDetector(
                onTap: _toggleHud,
                behavior: HitTestBehavior.translucent,
                child: ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.fromLTRB(
                    20,
                    MediaQuery.of(context).padding.top + 50,
                    20,
                    MediaQuery.of(context).padding.bottom + 80,
                  ),
                  itemCount: _loadedChapters.length + (_isLoadingNext ? 1 : 0),
                  itemBuilder: (context, chapterIdx) {
                    if (chapterIdx >= _loadedChapters.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32.0),
                        child: Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFF6C63FF)),
                        ),
                      );
                    }

                    final loaded = _loadedChapters[chapterIdx];
                    final chapter = loaded.chapter;
                    final key = _chapterKeys.putIfAbsent(
                      loaded.directoryItem.url,
                      () => GlobalKey(debugLabel: 'chapter_$chapterIdx'),
                    );

                    return KeyedSubtree(
                      key: ValueKey(loaded.directoryItem.url),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                        // Chapter Divider (if not first)
                        if (chapterIdx > 0) ...[
                          const SizedBox(height: 40),
                          Row(
                            children: [
                              Expanded(
                                  child: Divider(
                                      color: palette.secondaryTextColor
                                          .withValues(alpha: 0.3))),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  'NEXT CHAPTER',
                                  style: TextStyle(
                                    fontSize: 10,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.bold,
                                    color: palette.secondaryTextColor,
                                  ),
                                ),
                              ),
                              Expanded(
                                  child: Divider(
                                      color: palette.secondaryTextColor
                                          .withValues(alpha: 0.3))),
                            ],
                          ),
                          const SizedBox(height: 40),
                        ],

                        // Chapter Title Header
                        Text(
                          chapter.title,
                          key: key,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: settings.fontSize + 4,
                            fontWeight: FontWeight.bold,
                            color: palette.textColor,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Paragraphs List
                        ...chapter.paragraphs.map(
                          (para) => Padding(
                            padding: EdgeInsets.only(
                                bottom: settings.paragraphSpacing),
                            child: Text(
                              para,
                              textAlign: TextAlign.left,
                              style: textStyle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                  },
                ),
              ),

            // In-App Software Dimmer Overlay
            if (settings.dimmerOpacity > 0.0)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    color:
                        Colors.black.withValues(alpha: settings.dimmerOpacity),
                  ),
                ),
              ),

            // Top HUD Overlay
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              top: _showHud ? 0 : -100,
              left: 0,
              right: 0,
              child: Container(
                color: palette.surfaceColor.withValues(alpha: 0.95),
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 6,
                  bottom: 8,
                  left: 8,
                  right: 8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: palette.textColor),
                      onPressed: () {
                        _flushReadingProgress();
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  widget.novelTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: palette.secondaryTextColor,
                                  ),
                                ),
                              ),
                              if (widget.isLocalMode) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 5, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2E7D32)
                                        .withValues(alpha: 0.8),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'OFFLINE',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            _currentVisibleChapter?.title ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: palette.textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.text_format,
                          color: Color(0xFF6C63FF)),
                      onPressed: () => _showTypographySheet(context),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom HUD Overlay with accessible Chapter Selector in middle
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              bottom: _showHud ? 0 : -100,
              left: 0,
              right: 0,
              child: Container(
                color: palette.surfaceColor.withValues(alpha: 0.95),
                padding: EdgeInsets.only(
                  top: 10,
                  bottom: MediaQuery.of(context).padding.bottom + 8,
                  left: 16,
                  right: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(Icons.skip_previous, color: palette.textColor),
                      tooltip: 'Previous Chapter',
                      onPressed:
                          _hasPreviousChapter ? _goToPreviousChapter : null,
                    ),
                    // Centered HUD Chapter Selector
                    Semantics(
                      button: true,
                      label: 'Open Table of Contents',
                      child: Tooltip(
                        message: 'Table of Contents',
                        child: InkWell(
                          onTap: () => _showChapterSelector(context),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF222222),
                              borderRadius: BorderRadius.circular(20),
                              border:
                                  Border.all(color: const Color(0xFF333333)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.format_list_bulleted,
                                    size: 16, color: Color(0xFF6C63FF)),
                                const SizedBox(width: 8),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.of(context).size.width *
                                            0.45,
                                  ),
                                  child: Text(
                                    _currentVisibleChapter != null
                                        ? (_currentVisibleChapter!
                                                    .chapterNumber !=
                                                null
                                            ? 'Ch. ${_currentVisibleChapter!.chapterNumber!.toStringAsFixed(0)} - ${_currentVisibleChapter!.title}'
                                            : _currentVisibleChapter!.title)
                                        : 'Chapters',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: palette.textColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(Icons.unfold_more,
                                    size: 16,
                                    color: palette.secondaryTextColor),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.skip_next, color: palette.textColor),
                      tooltip: 'Next Chapter',
                      onPressed: _hasNextChapter ? _goToNextChapter : null,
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

  void _showChapterSelector(BuildContext context) {
    final current = _currentVisibleChapter;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          decoration: const BoxDecoration(
            color: Color(0xFF161616),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Table of Contents',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${_directory.length} chapters',
                      style:
                          const TextStyle(fontSize: 12, color: Colors.white54),
                    ),
                  ],
                ),
              ),
              const Divider(color: Color(0xFF262626), height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: _directory.length,
                  itemBuilder: (context, index) {
                    final chapter = _directory[index];
                    final isCurrent =
                        current != null && current.url == chapter.url;

                    return Semantics(
                      button: true,
                      selected: isCurrent,
                      label:
                          '${chapter.title}${isCurrent ? ", currently reading" : ""}',
                      child: ListTile(
                        dense: true,
                        tileColor: isCurrent
                            ? const Color(0xFF6C63FF).withValues(alpha: 0.15)
                            : null,
                        leading: isCurrent
                            ? const Icon(Icons.check_circle,
                                color: Color(0xFF6C63FF), size: 18)
                            : const Icon(Icons.article_outlined,
                                color: Colors.white38, size: 18),
                        title: Text(
                          chapter.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                isCurrent ? FontWeight.bold : FontWeight.normal,
                            color: isCurrent
                                ? const Color(0xFFB39DDB)
                                : Colors.white,
                          ),
                        ),
                        trailing: isCurrent
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF6C63FF)
                                      .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                      color: const Color(0xFF6C63FF)),
                                ),
                                child: const Text(
                                  'CURRENT',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFB39DDB),
                                  ),
                                ),
                              )
                            : null,
                        onTap: () {
                          Navigator.of(ctx).pop();
                          if (!isCurrent) {
                            _flushReadingProgress();
                            _jumpToChapter(chapter.url);
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _goToPreviousChapter() {
    final current = _currentVisibleChapter;
    if (current == null) return;
    final index = _directory.indexWhere((c) => c.url == current.url);
    if (index > 0) {
      final prev = _directory[index - 1];
      _jumpToChapter(prev.url);
    }
  }

  void _goToNextChapter() {
    final current = _currentVisibleChapter;
    if (current == null) return;
    final index = _directory.indexWhere((c) => c.url == current.url);
    if (index < _directory.length - 1) {
      final next = _directory[index + 1];
      _jumpToChapter(next.url);
    }
  }

  void _jumpToChapter(String chapterUrl) {
    _flushReadingProgress();
    _replacingReader = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ReaderScreen(
          novelTitle: widget.novelTitle,
          novelUrl: widget.novelUrl,
          sourceId: widget.sourceId,
          chapters: _directory,
          initialChapterUrl: chapterUrl,
          isLocalMode: widget.isLocalMode,
          coverUrl: widget.coverUrl,
        ),
      ),
    );
  }

  void _showTypographySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const _TypographySettingsSheet(),
    );
  }
}

class _TypographySettingsSheet extends ConsumerWidget {
  const _TypographySettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(readerSettingsProvider);
    final notifier = ref.read(readerSettingsProvider.notifier);

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).padding.bottom + 16,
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
            const Text(
              'Reader Settings',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            const SizedBox(height: 16),

            // Themes Row
            const Text('THEME PALETTE',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54)),
            const SizedBox(height: 8),
            Row(
              children: [
                _ThemeButton(
                  label: 'OLED Black',
                  bg: const Color(0xFF000000),
                  fg: const Color(0xFFE0E0E0),
                  selected: settings.themeMode == ReaderThemeMode.oledBlack,
                  onTap: () => notifier.setThemeMode(ReaderThemeMode.oledBlack),
                ),
                const SizedBox(width: 8),
                _ThemeButton(
                  label: 'Charcoal',
                  bg: const Color(0xFF121212),
                  fg: const Color(0xFFEDEDED),
                  selected:
                      settings.themeMode == ReaderThemeMode.midnightCharcoal,
                  onTap: () =>
                      notifier.setThemeMode(ReaderThemeMode.midnightCharcoal),
                ),
                const SizedBox(width: 8),
                _ThemeButton(
                  label: 'Sepia',
                  bg: const Color(0xFFFBF0D9),
                  fg: const Color(0xFF5F4B32),
                  selected: settings.themeMode == ReaderThemeMode.vintageSepia,
                  onTap: () =>
                      notifier.setThemeMode(ReaderThemeMode.vintageSepia),
                ),
                const SizedBox(width: 8),
                _ThemeButton(
                  label: 'Paper',
                  bg: const Color(0xFFFFFFFF),
                  fg: const Color(0xFF1F1F1F),
                  selected: settings.themeMode == ReaderThemeMode.cleanPaper,
                  onTap: () =>
                      notifier.setThemeMode(ReaderThemeMode.cleanPaper),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Font Family Choice
            const Text('FONT FAMILY',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                'Literata',
                'Merriweather',
                'Lora',
                'Inter',
                'Roboto Slab'
              ].map((font) {
                final isSelected = settings.fontFamily == font;
                return ChoiceChip(
                  label: Text(font,
                      style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.white : Colors.white60)),
                  selected: isSelected,
                  selectedColor: const Color(0xFF6C63FF),
                  backgroundColor: const Color(0xFF262626),
                  side: BorderSide.none,
                  onSelected: (_) => notifier.setFontFamily(font),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Font Size Slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Font Size',
                    style: TextStyle(color: Colors.white70)),
                Text('${settings.fontSize.toInt()} sp',
                    style: const TextStyle(color: Color(0xFF81C784))),
              ],
            ),
            Slider(
              value: settings.fontSize,
              min: 12.0,
              max: 32.0,
              activeColor: const Color(0xFF6C63FF),
              onChanged: (v) => notifier.setFontSize(v),
            ),

            // Line Height Slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Line Height',
                    style: TextStyle(color: Colors.white70)),
                Text(settings.lineHeight.toStringAsFixed(1),
                    style: const TextStyle(color: Color(0xFF81C784))),
              ],
            ),
            Slider(
              value: settings.lineHeight,
              min: 1.2,
              max: 2.2,
              activeColor: const Color(0xFF6C63FF),
              onChanged: (v) => notifier.setLineHeight(v),
            ),

            // In-App Screen Dimmer Slider (0% to 75%)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.dark_mode_outlined,
                        size: 16, color: Colors.white70),
                    SizedBox(width: 6),
                    Text('Screen Dimmer',
                        style: TextStyle(color: Colors.white70)),
                  ],
                ),
                Text(
                  '${(settings.dimmerOpacity * 100).toInt()}%',
                  style: const TextStyle(color: Color(0xFF81C784)),
                ),
              ],
            ),
            Slider(
              value: settings.dimmerOpacity,
              min: 0.0,
              max: 0.75,
              activeColor: const Color(0xFF6C63FF),
              onChanged: (v) => notifier.setDimmerOpacity(v),
            ),
            const SizedBox(height: 8),

            // Volume Buttons Navigation Switch
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Volume Button Navigation',
                  style: TextStyle(color: Colors.white)),
              subtitle: const Text(
                  'Turn pages using physical hardware volume keys',
                  style: TextStyle(fontSize: 12, color: Colors.white54)),
              value: settings.volumeNavigation,
              activeColor: const Color(0xFF6C63FF),
              onChanged: (v) => notifier.setVolumeNavigation(v),
            ),

            // Keep Screen On Switch
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Keep Screen On',
                  style: TextStyle(color: Colors.white)),
              subtitle: const Text(
                  'Prevent display from sleeping while reading',
                  style: TextStyle(fontSize: 12, color: Colors.white54)),
              value: settings.keepScreenOn,
              activeColor: const Color(0xFF6C63FF),
              onChanged: (v) => notifier.setKeepScreenOn(v),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeButton extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeButton({
    required this.label,
    required this.bg,
    required this.fg,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? const Color(0xFF6C63FF) : Colors.white24,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(
                'Aa',
                style: TextStyle(
                    color: fg, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(color: fg.withValues(alpha: 0.8), fontSize: 9),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
