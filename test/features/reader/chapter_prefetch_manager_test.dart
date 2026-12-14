import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:web_reader_client/core/models/chapter_directory_item.dart';
import 'package:web_reader_client/core/models/standardized_chapter.dart';
import 'package:web_reader_client/core/network/exceptions.dart';
import 'package:web_reader_client/features/novel_detail/novel_repository.dart';
import 'package:web_reader_client/features/reader/chapter_prefetch_manager.dart';

class MockNovelRepository extends Mock implements NovelRepository {}

void main() {
  group('ChapterPrefetchManager Tests', () {
    late MockNovelRepository mockNovelRepo;
    late ChapterPrefetchManager prefetchManager;

    const sourceId = 'novelfull';
    const novelUrl = 'https://novelfull.com/novel-test.html';
    const novelTitle = 'Novel Test';

    final chapters = [
      const ChapterDirectoryItem(id: '1', title: 'Chapter 1', url: 'https://novelfull.com/ch-1.html', chapterNumber: 1.0),
      const ChapterDirectoryItem(id: '2', title: 'Chapter 2', url: 'https://novelfull.com/ch-2.html', chapterNumber: 2.0),
      const ChapterDirectoryItem(id: '3', title: 'Chapter 3', url: 'https://novelfull.com/ch-3.html', chapterNumber: 3.0),
      const ChapterDirectoryItem(id: '4', title: 'Chapter 4', url: 'https://novelfull.com/ch-4.html', chapterNumber: 4.0),
      const ChapterDirectoryItem(id: '5', title: 'Chapter 5', url: 'https://novelfull.com/ch-5.html', chapterNumber: 5.0),
    ];

    StandardizedChapter makeChapter(String title, String url) {
      return StandardizedChapter(
        title: title,
        paragraphs: ['Paragraph in $title'],
        sourceId: sourceId,
        nextChapterUrl: null,
        prevChapterUrl: null,
      );
    }

    setUp(() {
      mockNovelRepo = MockNovelRepository();
      prefetchManager = ChapterPrefetchManager(novelRepo: mockNovelRepo);
      prefetchManager.setNovel(sourceId: sourceId, novelUrl: novelUrl);
    });

    test('getOrFetchChapter returns immediately and caches content', () async {
      when(() => mockNovelRepo.getChapterContent(
            sourceId,
            chapters[0].url,
            novelTitle: novelTitle,
            novelUrl: novelUrl,
          )).thenAnswer((_) async => makeChapter('Chapter 1', chapters[0].url));

      final res = await prefetchManager.getOrFetchChapter(
        item: chapters[0],
        novelTitle: novelTitle,
        isLocalMode: false,
      );

      expect(res.title, equals('Chapter 1'));
      expect(prefetchManager.isCached(chapters[0].url), isTrue);

      // Second retrieval uses cache, does not call novelRepo again
      final cachedRes = await prefetchManager.getOrFetchChapter(
        item: chapters[0],
        novelTitle: novelTitle,
        isLocalMode: false,
      );
      expect(cachedRes.title, equals('Chapter 1'));
      verify(() => mockNovelRepo.getChapterContent(
            sourceId,
            chapters[0].url,
            novelTitle: novelTitle,
            novelUrl: novelUrl,
          )).called(1);
    });

    test('prefetchNextChapters fetches next 3 chapters into cache', () async {
      for (int i = 1; i <= 3; i++) {
        when(() => mockNovelRepo.getChapterContent(
              sourceId,
              chapters[i].url,
              novelTitle: novelTitle,
              novelUrl: novelUrl,
            )).thenAnswer((_) async => makeChapter('Chapter ${i + 1}', chapters[i].url));
      }

      prefetchManager.prefetchNextChapters(
        chapters: chapters,
        currentChapterUrl: chapters[0].url,
        novelTitle: novelTitle,
        isLocalMode: false,
        count: 3,
        delayBetween: Duration.zero,
      );

      await Future.delayed(const Duration(milliseconds: 50));

      expect(prefetchManager.isCached(chapters[1].url), isTrue);
      expect(prefetchManager.isCached(chapters[2].url), isTrue);
      expect(prefetchManager.isCached(chapters[3].url), isTrue);
      expect(prefetchManager.isCached(chapters[4].url), isFalse);
    });

    test('prefetchNextChapters spaces requests sequentially with delayBetween', () async {
      final requestTimes = <DateTime>[];

      for (int i = 1; i <= 3; i++) {
        when(() => mockNovelRepo.getChapterContent(
              sourceId,
              chapters[i].url,
              novelTitle: novelTitle,
              novelUrl: novelUrl,
            )).thenAnswer((_) async {
          requestTimes.add(DateTime.now());
          return makeChapter('Chapter ${i + 1}', chapters[i].url);
        });
      }

      prefetchManager.prefetchNextChapters(
        chapters: chapters,
        currentChapterUrl: chapters[0].url,
        novelTitle: novelTitle,
        isLocalMode: false,
        count: 3,
        delayBetween: const Duration(milliseconds: 50),
      );

      await Future.delayed(const Duration(milliseconds: 200));

      expect(requestTimes.length, equals(3));
      final delta1 = requestTimes[1].difference(requestTimes[0]).inMilliseconds;
      final delta2 = requestTimes[2].difference(requestTimes[1]).inMilliseconds;
      expect(delta1, greaterThanOrEqualTo(30));
      expect(delta2, greaterThanOrEqualTo(30));
    });

    test('offline reads ignore online memory cache for the same novel', () async {
      final item = chapters.first;
      when(() => mockNovelRepo.getChapterContent(sourceId, item.url,
              novelTitle: novelTitle, novelUrl: novelUrl))
          .thenAnswer((_) async => makeChapter('Online', item.url));
      when(() => mockNovelRepo.getLocalChapterContent(
              source: sourceId, chapterUrl: item.url, novelUrl: novelUrl))
          .thenAnswer((_) async => makeChapter('Local', item.url));
      await prefetchManager.getOrFetchChapter(
          item: item, novelTitle: novelTitle, isLocalMode: false);
      final local = await prefetchManager.getOrFetchChapter(
          item: item, novelTitle: novelTitle, isLocalMode: true);
      expect(local.title, 'Local');
    });

    test('deduplicates in-flight requests for the same chapter', () async {
      when(() => mockNovelRepo.getChapterContent(
            sourceId,
            chapters[0].url,
            novelTitle: novelTitle,
            novelUrl: novelUrl,
          )).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 20));
        return makeChapter('Chapter 1', chapters[0].url);
      });

      // Fire two concurrent calls for the exact same chapter
      final f1 = prefetchManager.getOrFetchChapter(
        item: chapters[0],
        novelTitle: novelTitle,
        isLocalMode: false,
      );
      final f2 = prefetchManager.getOrFetchChapter(
        item: chapters[0],
        novelTitle: novelTitle,
        isLocalMode: false,
      );

      final results = await Future.wait([f1, f2]);
      expect(results[0].title, equals('Chapter 1'));
      expect(results[1].title, equals('Chapter 1'));

      // Repo should only be called once
      verify(() => mockNovelRepo.getChapterContent(
            sourceId,
            chapters[0].url,
            novelTitle: novelTitle,
            novelUrl: novelUrl,
          )).called(1);
    });

    test('discards stale in-flight results when novel is switched', () async {
      when(() => mockNovelRepo.getChapterContent(
            sourceId,
            chapters[0].url,
            novelTitle: novelTitle,
            novelUrl: novelUrl,
          )).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 50));
        return makeChapter('Chapter 1', chapters[0].url);
      });

      final f1 = prefetchManager.getOrFetchChapter(
        item: chapters[0],
        novelTitle: novelTitle,
        isLocalMode: false,
      );

      // Switch novel while request is in flight
      prefetchManager.setNovel(sourceId: 'royalroad', novelUrl: 'https://royalroad.com/other-novel');

      await f1;

      // Old chapter must not exist in cache of new novel
      expect(prefetchManager.isCached(chapters[0].url), isFalse);
    });

    test('strict offline mode uses getLocalChapterContent with zero network calls', () async {
      when(() => mockNovelRepo.getLocalChapterContent(
            source: sourceId,
            chapterUrl: chapters[0].url,
            novelUrl: novelUrl,
          )).thenAnswer((_) async => makeChapter('Local Chapter 1', chapters[0].url));

      final res = await prefetchManager.getOrFetchChapter(
        item: chapters[0],
        novelTitle: novelTitle,
        isLocalMode: true,
      );

      expect(res.title, equals('Local Chapter 1'));
      verify(() => mockNovelRepo.getLocalChapterContent(
            source: sourceId,
            chapterUrl: chapters[0].url,
            novelUrl: novelUrl,
          )).called(1);
      verifyNever(() => mockNovelRepo.getChapterContent(any(), any(),
          novelTitle: any(named: 'novelTitle'), novelUrl: any(named: 'novelUrl')));
    });

    test('strict offline mode throws LocalChapterNotFoundException when not in cache', () async {
      when(() => mockNovelRepo.getLocalChapterContent(
            source: sourceId,
            chapterUrl: chapters[0].url,
            novelUrl: novelUrl,
          )).thenThrow(const LocalChapterNotFoundException(
        chapterUrl: 'https://novelfull.com/ch-1.html',
        sourceId: sourceId,
      ));

      expect(
        () => prefetchManager.getOrFetchChapter(
          item: chapters[0],
          novelTitle: novelTitle,
          isLocalMode: true,
        ),
        throwsA(isA<LocalChapterNotFoundException>()),
      );
      verifyNever(() => mockNovelRepo.getChapterContent(any(), any(),
          novelTitle: any(named: 'novelTitle'), novelUrl: any(named: 'novelUrl')));
    });
  });
}
