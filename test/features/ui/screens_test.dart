import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_reader_client/core/database/database.dart';
import 'package:web_reader_client/core/models/chapter_directory_item.dart';
import 'package:web_reader_client/core/models/novel_search_result.dart';
import 'package:web_reader_client/core/models/standardized_chapter.dart';
import 'package:web_reader_client/core/network/api_service.dart';
import 'package:web_reader_client/core/network/base_url_provider.dart';
import 'package:web_reader_client/core/services/chapter_crypto_service.dart';
import 'package:web_reader_client/core/theme/reader_theme.dart';
import 'package:web_reader_client/features/library/library_repository.dart';
import 'package:web_reader_client/features/library/library_screen.dart';
import 'package:web_reader_client/features/novel_detail/novel_detail_screen.dart';
import 'package:web_reader_client/features/reader/reader_screen.dart';
import 'package:web_reader_client/features/search/search_screen.dart';

class MockApiService extends Mock implements ApiService {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class SynchronousTestCryptoService extends ChapterCryptoService {
  @override
  Future<EncryptedChapterEnvelope> encryptChapter({
    required List<String> paragraphs,
    required String sourceId,
    required String chapterUrl,
    List<int>? keyOverride,
  }) async {
    final jsonStr = jsonEncode(paragraphs);
    final bytes = utf8.encode(jsonStr);
    return EncryptedChapterEnvelope(
      ciphertext: bytes,
      nonce: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      authTag: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16],
    );
  }

  @override
  Future<List<String>> decryptChapter({
    required List<int> ciphertext,
    required List<int> nonce,
    required List<int> authTag,
    required String sourceId,
    required String chapterUrl,
    List<int>? keyOverride,
  }) async {
    final jsonStr = utf8.decode(ciphertext);
    final decoded = jsonDecode(jsonStr) as List;
    return decoded.map((e) => e.toString()).toList();
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(const SavedNovelsCompanion());
  });

  late AppDatabase db;
  late MockApiService mockApiService;
  late MockLibraryRepository mockLibraryRepo;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'reader_volume_nav': false,
      'reader_keep_screen_on': false,
    });
    prefs = await SharedPreferences.getInstance();
    db = AppDatabase(NativeDatabase.memory());
    mockApiService = MockApiService();
    mockLibraryRepo = MockLibraryRepository();

    // Default stubs
    when(() => mockLibraryRepo.watchSavedNovels())
        .thenAnswer((_) => Stream.value([]));
    when(() => mockLibraryRepo.watchDownloadedNovelUrls())
        .thenAnswer((_) => Stream.value(<String>{}));
    when(() => mockLibraryRepo.watchDownloadedNovelsSummary())
        .thenAnswer((_) => Stream.value([]));
    when(() => mockLibraryRepo.getCachedNovelMetadata(any(), any()))
        .thenReturn(null);
    when(() => mockLibraryRepo.extractTitleFromUrl(any()))
        .thenReturn('Novel');
    when(() => mockLibraryRepo.watchOngoingReading(limit: any(named: 'limit')))
        .thenAnswer((_) => Stream.value([]));
    when(() => mockLibraryRepo.getOngoingReading(limit: any(named: 'limit')))
        .thenAnswer((_) async => []);
    when(() => mockLibraryRepo.hasDownloadedChapters(any()))
        .thenAnswer((_) async => false);
    when(() => mockLibraryRepo.getDownloadedChapters(any()))
        .thenAnswer((_) async => []);
    when(() => mockLibraryRepo.getReadingProgress(
          sourceId: any(named: 'sourceId'),
          novelUrl: any(named: 'novelUrl'),
        )).thenAnswer((_) async => null);
    when(() => mockLibraryRepo.updateReadingProgress(
          novelId: any(named: 'novelId'),
          chapterUrl: any(named: 'chapterUrl'),
          chapterIndex: any(named: 'chapterIndex'),
          scrollOffset: any(named: 'scrollOffset'),
        )).thenAnswer((_) async {});
    when(() => mockLibraryRepo.watchReadingProgress(any(), any()))
        .thenAnswer((_) => Stream.value(null));
    when(() => mockLibraryRepo.saveReadingProgress(
          sourceId: any(named: 'sourceId'),
          novelUrl: any(named: 'novelUrl'),
          novelTitle: any(named: 'novelTitle'),
          coverUrl: any(named: 'coverUrl'),
          chapterUrl: any(named: 'chapterUrl'),
          chapterTitle: any(named: 'chapterTitle'),
          chapterNumber: any(named: 'chapterNumber'),
          paragraphIndex: any(named: 'paragraphIndex'),
          paragraphOffset: any(named: 'paragraphOffset'),
          scrollOffset: any(named: 'scrollOffset'),
          lastReadAt: any(named: 'lastReadAt'),
        )).thenAnswer((_) async {});
  });

  tearDown(() async {
    await db.close();
  });

  Widget createTestWidget(
    Widget child, {
    List<Override> additionalOverrides = const [],
  }) {
    final defaultReaderSettings = ReaderSettingsNotifier(prefs);
    defaultReaderSettings.setVolumeNavigation(false);
    defaultReaderSettings.setKeepScreenOn(false);

    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
        apiServiceProvider.overrideWithValue(mockApiService),
        libraryRepositoryProvider.overrideWithValue(mockLibraryRepo),
        chapterCryptoServiceProvider.overrideWithValue(SynchronousTestCryptoService()),
        readerSettingsProvider.overrideWith((ref) => defaultReaderSettings),
        ...additionalOverrides,
      ],
      child: MaterialApp(
        theme: ThemeData.dark(),
        home: child,
      ),
    );
  }

  group('UI Screens End-to-End Tests', () {
    testWidgets('LibraryScreen displays saved novels in grid', (tester) async {
      final now = DateTime.now();
      final mockSavedNovels = [
        SavedNovel(
          id: 'novel_test_1',
          sourceId: 'novelfull',
          title: 'Lord of Mysteries',
          novelUrl: 'https://novelfull.com/lord-of-mysteries.html',
          coverUrl: null,
          lastReadChapterUrl: null,
          lastReadChapterIndex: 5.0,
          lastReadScrollOffset: 0.0,
          totalChapters: 1400,
          savedAt: now,
          updatedAt: now,
        ),
      ];

      await tester.pumpWidget(
        createTestWidget(
          LibraryScreen(onDiscoverPressed: () {}),
          additionalOverrides: [
            savedNovelsStreamProvider
                .overrideWith((ref) => Stream.value(mockSavedNovels)),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bookshelf'), findsOneWidget);
      expect(find.text('Lord of Mysteries'), findsOneWidget);
      expect(find.text('NOVELFULL'), findsOneWidget);
      expect(find.text('Ch. 5 / 1400'), findsOneWidget);
    });

    test('All Sources retains early results and merges late results', () async {
      final pending = Completer<SearchResponse>();
      SearchResponse result(String id) => SearchResponse(
            query: 'test',
            total: 1,
            results: [
              NovelSearchResult(id: id, title: id, url: '/book', sourceId: id),
            ],
          );
      when(() => mockApiService.search(
            query: 'test', source: any(named: 'source'), forceRefresh: false,
          )).thenAnswer((call) async {
        final source = call.namedArguments[#source];
        if (source == 'novelfull') return result('novelfull');
        if (source == 'royalroad') return pending.future;
        throw StateError('Unavailable');
      });
      final container = ProviderContainer(overrides: [
        apiServiceProvider.overrideWithValue(mockApiService),
        databaseProvider.overrideWithValue(db),
        searchQueryProvider.overrideWith((ref) => 'test'),
      ]);
      addTearDown(container.dispose);
      final totals = <int>[];
      container.listen(searchResultsProvider, (_, next) {
        if (next.hasValue) totals.add(next.requireValue!.total);
      });
      final first = await container.read(searchResultsProvider.future);
      expect(first!.total, 1);
      pending.complete(result('royalroad'));
      await pumpEventQueue();
      expect(totals, [1, 2, 2]);
      expect(container.read(searchResultsProvider).requireValue!.unavailable,
          contains('NovelFire / NovelPhoenix'));
    });

    test('All Sources surfaces a total outage as an error', () async {
      when(() => mockApiService.search(
            query: 'offline', source: any(named: 'source'), forceRefresh: false,
          )).thenThrow(StateError('Offline'));
      final container = ProviderContainer(overrides: [
        apiServiceProvider.overrideWithValue(mockApiService),
        databaseProvider.overrideWithValue(db),
        searchQueryProvider.overrideWith((ref) => 'offline'),
      ]);
      addTearDown(container.dispose);
      await expectLater(container.read(searchResultsProvider.future),
          throwsA(isA<StateError>()));
    });

    testWidgets('SearchScreen queries ApiService and renders results',
        (tester) async {
      const searchResponse = SearchResponse(
        query: 'Omniscient',
        total: 1,
        results: [
          NovelSearchResult(
            id: 'orv-1',
            title: "Omniscient Reader's Viewpoint",
            url: 'https://wuxiaworld.com/novel/orv',
            sourceId: 'wuxiaworld',
            latestChapter: 'Chapter 551',
          ),
        ],
        fromCache: true,
      );

      when(() => mockApiService.search(
            query: 'Omniscient',
            source: any(named: 'source'),
            forceRefresh: false,
          )).thenAnswer((_) async => searchResponse);

      await tester.pumpWidget(createTestWidget(const SearchScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Global Search'), findsOneWidget);

      // Enter query
      await tester.enterText(find.byType(TextField), 'Omniscient');
      // Wait for 400ms debounce
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text("Omniscient Reader's Viewpoint"), findsOneWidget);
      expect(find.text('WUXIAWORLD'), findsOneWidget);
      expect(find.text('Cache Hit (<5ms)'), findsOneWidget);
    });

    testWidgets('NovelDetailScreen loads chapters and bookmarks novel',
        (tester) async {
      const chaptersResponse = ChapterListResponse(
        sourceId: 'novelfull',
        novelUrl: 'https://novelfull.com/novel-detail',
        total: 2,
        chapters: [
          ChapterDirectoryItem(
              id: '1',
              title: 'Chapter 1: Awaken',
              url: 'https://novelfull.com/ch-1',
              chapterNumber: 1.0),
          ChapterDirectoryItem(
              id: '2',
              title: 'Chapter 2: The Path',
              url: 'https://novelfull.com/ch-2',
              chapterNumber: 2.0),
        ],
      );

      when(() => mockApiService.getChapters(
            source: 'novelfull',
            novelUrl: 'https://novelfull.com/novel-detail',
            forceRefresh: false,
          )).thenAnswer((_) async => chaptersResponse);

      when(() => mockLibraryRepo.watchSavedNovels())
          .thenAnswer((_) => Stream.value([]));
      when(() => mockLibraryRepo.watchDownloadedChapters(any()))
          .thenAnswer((_) => Stream.value([]));
      when(() => mockLibraryRepo.saveNovel(any())).thenAnswer((_) async {});

      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        createTestWidget(
          const NovelDetailScreen(
            novelUrl: 'https://novelfull.com/novel-detail',
            sourceId: 'novelfull',
            initialTitle: 'Solo Leveling',
          ),
          additionalOverrides: [
            savedNovelsStreamProvider.overrideWith((ref) => Stream.value([])),
            novelChaptersProvider((
              source: 'novelfull',
              url: 'https://novelfull.com/novel-detail',
              forceRefresh: false
            )).overrideWith((ref) async => chaptersResponse),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Solo Leveling'), findsOneWidget);
      expect(find.text('Chapter 1: Awaken'), findsOneWidget);
      expect(find.text('Chapter 2: The Path'), findsOneWidget);
      expect(find.text('Bookmark'), findsOneWidget);
      expect(find.text('Start Reading'), findsOneWidget);

      // Tap Bookmark
      await tester.tap(find.text('Bookmark'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      verify(() => mockLibraryRepo.saveNovel(any())).called(1);

      await tester.tap(find.text('Custom Range'));
      await tester.pumpAndSettle();
      final start = find.byType(TextField).at(1);
      for (final invalid in ['', '0', '999']) {
        await tester.enterText(start, invalid);
        await tester.pump();
        expect(find.text('Enter a range from 1 to 2'), findsOneWidget);
      }
      await tester.enterText(start, 'a1');
      await tester.pump();
      expect(find.text('Download 2 Chapters'), findsOneWidget);
    });

    testWidgets(
        'NovelDetailScreen displays Resume button and jumps to exact chapter when reading progress exists',
        (tester) async {
      const chaptersResponse = ChapterListResponse(
        sourceId: 'novelfull',
        novelUrl: 'https://novelfull.com/novel-detail',
        total: 2,
        chapters: [
          ChapterDirectoryItem(
              id: '1',
              title: 'Chapter 1: Awaken',
              url: 'https://novelfull.com/ch-1',
              chapterNumber: 1.0),
          ChapterDirectoryItem(
              id: '2',
              title: 'Chapter 2: The Path',
              url: 'https://novelfull.com/ch-2',
              chapterNumber: 2.0),
        ],
      );

      final ongoingProgressItem = ReadingProgressData(
        sourceId: 'novelfull',
        novelUrl: 'https://novelfull.com/novel-detail',
        novelTitle: 'Solo Leveling',
        chapterUrl: 'https://novelfull.com/ch-2',
        chapterTitle: 'Chapter 2: The Path',
        chapterNumber: 2.0,
        paragraphIndex: 4,
        paragraphOffset: 0,
        scrollOffset: 125.0,
        lastReadAt: DateTime.now(),
      );

      when(() => mockApiService.getChapters(
            source: 'novelfull',
            novelUrl: 'https://novelfull.com/novel-detail',
            forceRefresh: false,
          )).thenAnswer((_) async => chaptersResponse);

      when(() => mockLibraryRepo.watchSavedNovels())
          .thenAnswer((_) => Stream.value([]));
      when(() => mockLibraryRepo.watchDownloadedChapters(any()))
          .thenAnswer((_) => Stream.value([]));
      when(() => mockLibraryRepo.watchReadingProgress(
            'novelfull', 'https://novelfull.com/novel-detail'))
          .thenAnswer((_) => Stream.value(ongoingProgressItem));

      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        createTestWidget(
          const NovelDetailScreen(
            novelUrl: 'https://novelfull.com/novel-detail',
            sourceId: 'novelfull',
            initialTitle: 'Solo Leveling',
          ),
          additionalOverrides: [
            savedNovelsStreamProvider.overrideWith((ref) => Stream.value([])),
            ongoingReadingStreamProvider.overrideWith((ref) => Stream.value([])),
            novelChaptersProvider((
              source: 'novelfull',
              url: 'https://novelfull.com/novel-detail',
              forceRefresh: false
            )).overrideWith((ref) async => chaptersResponse),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Resume Ch. 2'), findsOneWidget);
    });

    testWidgets('short first chapter appends and saves a chapter-relative offset',
        (tester) async {
      const chapters = [
        ChapterDirectoryItem(id: '1', title: 'Intro', url: 'one'),
        ChapterDirectoryItem(id: '2', title: 'Second', url: 'two'),
      ];
      for (final item in chapters) {
        when(() => mockApiService.getChapterContent(
              source: 'test', chapterUrl: item.url, novelTitle: 'Book',
            )).thenAnswer((_) async => StandardizedChapter(
              sourceId: 'test',
              title: item.title,
              paragraphs: List.filled(item.id == '1' ? 1 : 60, 'Paragraph'),
            ));
      }
      await tester.pumpWidget(createTestWidget(const ReaderScreen(
        sourceId: 'test',
        novelTitle: 'Book',
        novelUrl: 'book',
        initialChapterUrl: 'one',
        coverUrl: 'cover',
        chapters: chapters,
      )));
      await tester.pumpAndSettle();
      final titleY = tester.getTopLeft(find.text('Second').first).dy;
      final list = tester.widget<ListView>(find.byType(ListView));
      list.controller!.jumpTo(titleY - 50 + 200);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final offset = verify(() => mockLibraryRepo.saveReadingProgress(
        sourceId: 'test',
        novelTitle: 'Book',
        novelUrl: 'book',
        coverUrl: 'cover',
        chapterUrl: 'two',
        chapterTitle: 'Second',
        chapterNumber: any(named: 'chapterNumber'),
        paragraphIndex: any(named: 'paragraphIndex'),
        paragraphOffset: any(named: 'paragraphOffset'),
        scrollOffset: captureAny(named: 'scrollOffset'),
        lastReadAt: any(named: 'lastReadAt'),
      )).captured.last;
      expect(offset, closeTo(200, 1));
    });

    testWidgets(
        'ReaderScreen renders chapter paragraphs and opens settings sheet',
        (tester) async {
      const chapterContent = StandardizedChapter(
        title: 'Chapter 1: Awaken',
        chapterNumber: 1.0,
        paragraphs: [
          'The world changed in an instant.',
          'Dungeons opened across the globe.',
        ],
        sourceId: 'novelfull',
      );

      when(() => mockApiService.getChapterContent(
            source: 'novelfull',
            chapterUrl: 'https://novelfull.com/ch-1',
            novelTitle: 'Solo Leveling',
          )).thenAnswer((_) async => chapterContent);

      when(() => mockLibraryRepo.updateReadingProgress(
            novelId: any(named: 'novelId'),
            chapterUrl: any(named: 'chapterUrl'),
            chapterIndex: any(named: 'chapterIndex'),
            scrollOffset: any(named: 'scrollOffset'),
          )).thenAnswer((_) async {});

      // Turn off hardware volume nav in test
      final readerSettingsNotifier = ReaderSettingsNotifier(prefs);
      readerSettingsNotifier.setVolumeNavigation(false);
      readerSettingsNotifier.setKeepScreenOn(false);

      await tester.pumpWidget(
        createTestWidget(
          const ReaderScreen(
            novelTitle: 'Solo Leveling',
            novelUrl: 'https://novelfull.com/novel-detail',
            sourceId: 'novelfull',
            chapters: [
              ChapterDirectoryItem(
                  id: '1',
                  title: 'Chapter 1: Awaken',
                  url: 'https://novelfull.com/ch-1',
                  chapterNumber: 1.0),
            ],
            initialChapterUrl: 'https://novelfull.com/ch-1',
          ),
          additionalOverrides: [
            readerSettingsProvider
                .overrideWith((ref) => readerSettingsNotifier),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('The world changed in an instant.'), findsOneWidget);
      expect(find.text('Dungeons opened across the globe.'), findsOneWidget);

      // Open reader typography settings bottom sheet
      final typographyButton = find.byIcon(Icons.text_format);
      expect(typographyButton, findsOneWidget);
      await tester.tap(typographyButton);
      await tester.pumpAndSettle();

      expect(find.text('Reader Settings'), findsOneWidget);
      expect(find.text('OLED Black'), findsOneWidget);
      expect(find.text('Volume Button Navigation'), findsOneWidget);
    });

    testWidgets(
        'Downloaded filter in LibraryScreen excludes novels with zero downloaded chapters',
        (tester) async {
      final now = DateTime.now();
      final mockSavedNovels = [
        SavedNovel(
          id: 'novel_downloaded',
          sourceId: 'novelfull',
          title: 'Downloaded Novel',
          novelUrl: 'https://novelfull.com/downloaded.html',
          coverUrl: null,
          lastReadChapterUrl: null,
          lastReadChapterIndex: null,
          lastReadScrollOffset: 0.0,
          totalChapters: 100,
          savedAt: now,
          updatedAt: now,
        ),
        SavedNovel(
          id: 'novel_not_downloaded',
          sourceId: 'novelfull',
          title: 'Not Downloaded Novel',
          novelUrl: 'https://novelfull.com/not-downloaded.html',
          coverUrl: null,
          lastReadChapterUrl: null,
          lastReadChapterIndex: null,
          lastReadScrollOffset: 0.0,
          totalChapters: 50,
          savedAt: now,
          updatedAt: now,
        ),
      ];

      final downloadedUrls = {'https://novelfull.com/downloaded.html'};

      await tester.pumpWidget(
        createTestWidget(
          LibraryScreen(onDiscoverPressed: () {}),
          additionalOverrides: [
            savedNovelsStreamProvider
                .overrideWith((ref) => Stream.value(mockSavedNovels)),
            downloadedNovelUrlsStreamProvider
                .overrideWith((ref) => Stream.value(downloadedUrls)),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // On 'All' tab, both novels are present
      expect(find.text('Downloaded Novel'), findsOneWidget);
      expect(find.text('Not Downloaded Novel'), findsOneWidget);

      // Tap 'Downloaded' filter chip
      await tester.tap(find.text('Downloaded'));
      await tester.pumpAndSettle();

      // Downloaded novel is shown, non-downloaded novel is filtered out
      expect(find.text('Downloaded Novel'), findsOneWidget);
      expect(find.text('Not Downloaded Novel'), findsNothing);
    });

    testWidgets(
        'Tapping downloaded novel on Bookshelf launches reader with zero ApiService calls',
        (tester) async {
      final now = DateTime.now();
      final novel = SavedNovel(
        id: 'novel_offline',
        sourceId: 'novelfull',
        title: 'Offline Solo Novel',
        novelUrl: 'https://novelfull.com/solo.html',
        coverUrl: null,
        lastReadChapterUrl: null,
        lastReadChapterIndex: null,
        lastReadScrollOffset: 0.0,
        totalChapters: 10,
        savedAt: now,
        updatedAt: now,
      );

      // Setup downloaded chapters in database and repository
      final cryptoService = SynchronousTestCryptoService();
      final envelope1 = await cryptoService.encryptChapter(
        paragraphs: ['First offline line', 'Second offline line'],
        sourceId: 'novelfull',
        chapterUrl: 'https://novelfull.com/solo/ch-1.html',
      );

      await tester.runAsync(() async {
        await db.into(db.downloadedChapters).insert(
              DownloadedChaptersCompanion.insert(
                chapterUrl: 'https://novelfull.com/solo/ch-1.html',
                novelUrl: 'https://novelfull.com/solo.html',
                sourceId: 'novelfull',
                chapterTitle: 'Chapter 1: Offline Awakening',
                chapterNumber: 1.0,
                encryptedPayload: Uint8List.fromList(envelope1.ciphertext),
                nonce: Uint8List.fromList(envelope1.nonce),
                authTag: Uint8List.fromList(envelope1.authTag),
                downloadedAt: now,
              ),
            );
      });

      when(() => mockLibraryRepo.hasDownloadedChapters(
          'https://novelfull.com/solo.html')).thenAnswer((_) async => true);
      when(() =>
          mockLibraryRepo.getDownloadedChapters(
              'https://novelfull.com/solo.html')).thenAnswer((_) async => [
            DownloadedChapter(
              chapterUrl: 'https://novelfull.com/solo/ch-1.html',
              novelUrl: 'https://novelfull.com/solo.html',
              sourceId: 'novelfull',
              chapterTitle: 'Chapter 1: Offline Awakening',
              chapterNumber: 1.0,
              encryptedPayload: Uint8List.fromList(envelope1.ciphertext),
              nonce: Uint8List.fromList(envelope1.nonce),
              authTag: Uint8List.fromList(envelope1.authTag),
              downloadedAt: now,
            ),
          ]);

      when(() => mockLibraryRepo.getReadingProgress(
            sourceId: 'novelfull',
            novelUrl: 'https://novelfull.com/solo.html',
          )).thenAnswer((_) async => null);

      await tester.pumpWidget(
        createTestWidget(
          LibraryScreen(onDiscoverPressed: () {}),
          additionalOverrides: [
            savedNovelsStreamProvider
                .overrideWith((ref) => Stream.value([novel])),
            downloadedNovelUrlsStreamProvider.overrideWith(
                (ref) => Stream.value({'https://novelfull.com/solo.html'})),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Tap on the novel card
      await tester.tap(find.text('Offline Solo Novel'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Verifies ReaderScreen opened directly showing the offline chapter
      expect(find.text('Chapter 1: Offline Awakening'), findsWidgets);
      expect(find.text('First offline line'), findsOneWidget);

      // Verify ZERO network / ApiService calls were made
      verifyZeroInteractions(mockApiService);
    });

    testWidgets(
        'ReaderScreen HUD bottom-middle chapter selector opens compact TOC sheet',
        (tester) async {
      final now = DateTime.now();
      final chapters = [
        const ChapterDirectoryItem(
          id: '1',
          title: 'Chapter 1: First Step',
          url: 'https://novel.com/ch1',
          chapterNumber: 1.0,
        ),
        const ChapterDirectoryItem(
          id: '2',
          title: 'Chapter 2: Second Step',
          url: 'https://novel.com/ch2',
          chapterNumber: 2.0,
        ),
      ];

      // Prepopulate SQLite with downloaded chapter for local mode
      final cryptoService = SynchronousTestCryptoService();
      final envelope2 = await cryptoService.encryptChapter(
        paragraphs: ['The path begins here.'],
        sourceId: 'royalroad',
        chapterUrl: 'https://novel.com/ch1',
      );

      await tester.runAsync(() async {
        await db.into(db.downloadedChapters).insert(
              DownloadedChaptersCompanion.insert(
                chapterUrl: 'https://novel.com/ch1',
                novelUrl: 'https://novel.com/novel',
                sourceId: 'royalroad',
                chapterTitle: 'Chapter 1: First Step',
                chapterNumber: 1.0,
                encryptedPayload: Uint8List.fromList(envelope2.ciphertext),
                nonce: Uint8List.fromList(envelope2.nonce),
                authTag: Uint8List.fromList(envelope2.authTag),
                downloadedAt: now,
              ),
            );
      });

      final readerSettingsNotifier = ReaderSettingsNotifier(prefs);
      readerSettingsNotifier.setVolumeNavigation(false);
      readerSettingsNotifier.setKeepScreenOn(false);

      await tester.pumpWidget(
        createTestWidget(
          ReaderScreen(
            novelTitle: 'Royal Journey',
            novelUrl: 'https://novel.com/novel',
            sourceId: 'royalroad',
            chapters: chapters,
            initialChapterUrl: 'https://novel.com/ch1',
            isLocalMode: true,
          ),
          additionalOverrides: [
            readerSettingsProvider
                .overrideWith((ref) => readerSettingsNotifier),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('The path begins here.'), findsOneWidget);

      // Find the bottom-middle HUD chapter selector button
      final tocButton = find.byTooltip('Table of Contents');
      expect(tocButton, findsOneWidget);

      // Tap TOC button
      await tester.tap(tocButton);
      await tester.pumpAndSettle();

      // Bottom sheet should open with Table of Contents and show both chapters
      expect(find.text('Table of Contents'), findsOneWidget);
      expect(find.text('Chapter 1: First Step'), findsWidgets);
      expect(find.text('Chapter 2: Second Step'), findsOneWidget);
      expect(find.text('CURRENT'), findsOneWidget); // Current chapter marked

      // Zero network interactions in local mode
      verifyZeroInteractions(mockApiService);
    });
  });
}
