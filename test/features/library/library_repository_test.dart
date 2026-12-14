import 'dart:typed_data';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:web_reader_client/core/database/database.dart';
import 'package:web_reader_client/core/models/chapter_directory_item.dart';
import 'package:web_reader_client/core/models/standardized_chapter.dart';
import 'package:web_reader_client/core/network/api_service.dart';
import 'package:web_reader_client/core/services/chapter_crypto_service.dart';
import 'package:web_reader_client/features/library/library_repository.dart';

class MockApiService extends Mock implements ApiService {}

void main() {
  group('LibraryRepository Offline Sync Tests', () {
    late AppDatabase db;
    late MockApiService mockApiService;
    late ChapterCryptoService cryptoService;
    late LibraryRepository libraryRepo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      mockApiService = MockApiService();
      cryptoService = ChapterCryptoService(masterKeyBytes: List.generate(32, (i) => i));
      libraryRepo = LibraryRepository(
        db: db,
        apiService: mockApiService,
        cryptoService: cryptoService,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('saveNovel and getSavedNovels persist bookmarks in Drift SQLite',
        () async {
      final now = DateTime.now();

      await libraryRepo.saveNovel(
        SavedNovelsCompanion.insert(
          id: 'novel_1',
          sourceId: 'royalroad',
          title: 'Defiance of the Fall',
          novelUrl: 'https://royalroad.com/fiction/100',
          savedAt: now,
          updatedAt: now,
        ),
      );

      final isSaved = await libraryRepo.isNovelSaved('novel_1');
      expect(isSaved, isTrue);

      final list = await libraryRepo.getSavedNovels();
      expect(list.length, equals(1));
      expect(list.first.title, equals('Defiance of the Fall'));
    });

    test('removeNovel deletes bookmark from Drift', () async {
      final now = DateTime.now();
      await libraryRepo.saveNovel(
        SavedNovelsCompanion.insert(
          id: 'novel_2',
          sourceId: 'wuxiaworld',
          title: 'Coiling Dragon',
          novelUrl: 'https://wuxiaworld.com/novel/cd',
          savedAt: now,
          updatedAt: now,
        ),
      );

      expect(await libraryRepo.isNovelSaved('novel_2'), isTrue);

      await libraryRepo.removeNovel('novel_2');
      expect(await libraryRepo.isNovelSaved('novel_2'), isFalse);
    });

    test(
        'updateReadingProgress updates ReadingProgress table independently of SavedNovels',
        () async {
      final now = DateTime.now();
      await libraryRepo.saveNovel(
        SavedNovelsCompanion.insert(
          id: 'novel_3',
          sourceId: 'novelfire',
          title: 'Shadow Slave',
          novelUrl: 'https://novelfire.net/novel/ss',
          savedAt: now,
          updatedAt: now,
        ),
      );

      await libraryRepo.updateReadingProgress(
        novelId: 'novel_3',
        chapterUrl: 'https://novelfire.net/novel/ss/ch-42',
        chapterIndex: 42.0,
        scrollOffset: 1250.0,
      );

      final progress = await libraryRepo.getReadingProgress(
        sourceId: 'novelfire',
        novelUrl: 'https://novelfire.net/novel/ss',
      );
      expect(progress, isNotNull);
      expect(progress!.chapterNumber, equals(42.0));
      expect(progress.scrollOffset, equals(1250.0));
      expect(
          progress.chapterUrl, equals('https://novelfire.net/novel/ss/ch-42'));

      // Progress survives novel removal from savedNovels
      await libraryRepo.removeNovel('novel_3');
      expect(await libraryRepo.isNovelSaved('novel_3'), isFalse);

      final progressAfterRemove = await libraryRepo.getReadingProgress(
        sourceId: 'novelfire',
        novelUrl: 'https://novelfire.net/novel/ss',
      );
      expect(progressAfterRemove, isNotNull);
      expect(progressAfterRemove!.chapterNumber, equals(42.0));
    });

    test(
        'getOngoingReading returns at most 10 unique novels ordered by lastReadAt descending',
        () async {
      final baseTime = DateTime(2026, 1, 1, 12, 0, 0);

      // Insert 12 progress items
      for (int i = 1; i <= 12; i++) {
        await libraryRepo.saveReadingProgress(
          sourceId: 'royalroad',
          novelUrl: 'https://royalroad.com/fiction/$i',
          novelTitle: 'Novel $i',
          chapterUrl: 'https://royalroad.com/fiction/$i/ch-1',
          chapterTitle: 'Chapter 1',
          chapterNumber: 1.0,
          lastReadAt: baseTime.add(Duration(minutes: i)),
        );
      }

      final ongoing = await libraryRepo.getOngoingReading(limit: 10);
      expect(ongoing.length, equals(10));
      // First item should be the most recently read (Novel 12)
      expect(ongoing.first.novelTitle, equals('Novel 12'));
      // Last item should be Novel 3 (items 1 and 2 excluded)
      expect(ongoing.last.novelTitle, equals('Novel 3'));

      // Upserting Novel 3 with new timestamp moves it to the top
      await libraryRepo.saveReadingProgress(
        sourceId: 'royalroad',
        novelUrl: 'https://royalroad.com/fiction/3',
        novelTitle: 'Novel 3',
        chapterUrl: 'https://royalroad.com/fiction/3/ch-2',
        chapterTitle: 'Chapter 2',
        chapterNumber: 2.0,
        lastReadAt: baseTime.add(const Duration(hours: 1)),
      );

      final updatedOngoing = await libraryRepo.getOngoingReading(limit: 10);
      expect(updatedOngoing.length, equals(10));
      expect(updatedOngoing.first.novelTitle, equals('Novel 3'));
      expect(updatedOngoing.first.chapterTitle, equals('Chapter 2'));
    });

    test(
        'getDownloadedChapters sorts chapters deterministically with numeric precedence',
        () async {
      final now = DateTime.now();
      final dummyPayload = Uint8List.fromList([1, 2, 3]);
      final dummyNonce = Uint8List.fromList(List.filled(12, 0));
      final dummyTag = Uint8List.fromList(List.filled(16, 0));

      final chapters = [
        DownloadedChaptersCompanion.insert(
          chapterUrl: 'https://novel.com/ch-10',
          novelUrl: 'https://novel.com/novel',
          sourceId: 'novelfull',
          chapterTitle: 'Chapter 10',
          chapterNumber: 10.0,
          encryptedPayload: dummyPayload,
          nonce: dummyNonce,
          authTag: dummyTag,
          downloadedAt: now.add(const Duration(seconds: 1)),
        ),
        DownloadedChaptersCompanion.insert(
          chapterUrl: 'https://novel.com/ch-2',
          novelUrl: 'https://novel.com/novel',
          sourceId: 'novelfull',
          chapterTitle: 'Chapter 2',
          chapterNumber: 2.0,
          encryptedPayload: dummyPayload,
          nonce: dummyNonce,
          authTag: dummyTag,
          downloadedAt: now.add(const Duration(seconds: 2)),
        ),
        DownloadedChaptersCompanion.insert(
          chapterUrl: 'https://novel.com/ch-1',
          novelUrl: 'https://novel.com/novel',
          sourceId: 'novelfull',
          chapterTitle: 'Chapter 1',
          chapterNumber: 1.0,
          encryptedPayload: dummyPayload,
          nonce: dummyNonce,
          authTag: dummyTag,
          downloadedAt: now.add(const Duration(seconds: 3)),
        ),
      ];

      for (final ch in chapters) {
        await db.into(db.downloadedChapters).insert(ch);
      }

      final localItems =
          await libraryRepo.getDownloadedChapters('https://novel.com/novel');
      expect(localItems.length, equals(3));
      expect(localItems[0].chapterNumber, equals(1.0));
      expect(localItems[1].chapterNumber, equals(2.0));
      expect(localItems[2].chapterNumber, equals(10.0));
    });

    test(
        'downloadChapter fetches content via ApiService and stores in DownloadedChapters',
        () async {
      const chapter = StandardizedChapter(
        title: 'Chapter 1: The First Step',
        chapterNumber: 1.0,
        paragraphs: ['In the beginning...', 'There was void.'],
        sourceId: 'royalroad',
        nextChapterUrl: 'https://royalroad.com/ch2',
      );

      when(() => mockApiService.getChapterContent(
            source: 'royalroad',
            chapterUrl: 'https://royalroad.com/ch1',
            novelTitle: 'Super Gene',
          )).thenAnswer((_) async => chapter);

      await libraryRepo.downloadChapter(
        sourceId: 'royalroad',
        novelUrl: 'https://royalroad.com/fiction/super-gene',
        chapterUrl: 'https://royalroad.com/ch1',
        chapterTitle: 'Chapter 1: The First Step',
        chapterNumber: 1.0,
        novelTitle: 'Super Gene',
      );

      final isDownloaded =
          await libraryRepo.isChapterDownloaded('https://royalroad.com/ch1');
      expect(isDownloaded, isTrue);

      final downloaded = await libraryRepo
          .getDownloadedChapters('https://royalroad.com/fiction/super-gene');
      expect(downloaded.length, equals(1));
      expect(
          downloaded.first.chapterTitle, equals('Chapter 1: The First Step'));
      expect(
          downloaded.first.nextChapterUrl, equals('https://royalroad.com/ch2'));
    });

    test(
        'downloadChaptersBatch downloads multiple chapters with progress callback',
        () async {
      when(() => mockApiService.getChapterContent(
            source: any(named: 'source'),
            chapterUrl: any(named: 'chapterUrl'),
            novelTitle: any(named: 'novelTitle'),
          )).thenAnswer((invocation) async {
        final url = invocation.namedArguments[#chapterUrl] as String;
        return StandardizedChapter(
          title: 'Title for $url',
          paragraphs: ['Paragraph content'],
          sourceId: 'novelfull',
        );
      });

      final chapters = [
        const ChapterDirectoryItem(
            id: '1',
            title: 'Ch 1',
            url: 'https://site.com/1',
            chapterNumber: 1.0),
        const ChapterDirectoryItem(
            id: '2',
            title: 'Ch 2',
            url: 'https://site.com/2',
            chapterNumber: 2.0),
        const ChapterDirectoryItem(
            id: '3',
            title: 'Ch 3',
            url: 'https://site.com/3',
            chapterNumber: 3.0),
      ];

      final progressEvents = <int>[];

      await libraryRepo.downloadChaptersBatch(
        sourceId: 'novelfull',
        novelUrl: 'https://site.com/novel',
        chapters: chapters,
        concurrency: 2,
        onProgress: (completed, total) {
          progressEvents.add(completed);
        },
      );

      expect(progressEvents.last, equals(3));
      final downloaded =
          await libraryRepo.getDownloadedChapters('https://site.com/novel');
      expect(downloaded.length, equals(3));

      // Test deleteDownloadedChaptersForNovel
      await libraryRepo
          .deleteDownloadedChaptersForNovel('https://site.com/novel');
      final remaining =
          await libraryRepo.getDownloadedChapters('https://site.com/novel');
      expect(remaining.isEmpty, isTrue);
    });
  });
}
