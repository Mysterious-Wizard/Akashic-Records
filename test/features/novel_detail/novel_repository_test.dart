import 'dart:typed_data';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:web_reader_client/core/database/database.dart';
import 'package:web_reader_client/core/models/chapter_directory_item.dart';
import 'package:web_reader_client/core/models/novel_search_result.dart';
import 'package:web_reader_client/core/models/standardized_chapter.dart';
import 'package:web_reader_client/core/network/api_service.dart';
import 'package:web_reader_client/core/network/exceptions.dart';
import 'package:web_reader_client/core/services/chapter_crypto_service.dart';
import 'package:web_reader_client/features/novel_detail/novel_repository.dart';

class MockApiService extends Mock implements ApiService {}

void main() {
  group('NovelRepository Tests', () {
    late AppDatabase db;
    late MockApiService mockApiService;
    late ChapterCryptoService cryptoService;
    late NovelRepository repository;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      mockApiService = MockApiService();
      cryptoService = ChapterCryptoService(masterKeyBytes: List.generate(32, (i) => i));
      repository = NovelRepository(
        apiService: mockApiService,
        db: db,
        cryptoService: cryptoService,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('searchNovels delegates to ApiService', () async {
      const searchResponse = SearchResponse(
        query: 'reverend',
        total: 1,
        results: [
          NovelSearchResult(
            id: 'ri-1',
            title: 'Reverend Insanity',
            url: 'https://novelfull.com/reverend-insanity.html',
            sourceId: 'novelfull',
          ),
        ],
      );

      when(() => mockApiService.search(
            query: 'reverend',
            source: 'novelfull',
            forceRefresh: false,
          )).thenAnswer((_) async => searchResponse);

      final res =
          await repository.searchNovels('reverend', source: 'novelfull');
      expect(res.total, equals(1));
      expect(res.results.first.title, equals('Reverend Insanity'));
      verify(() => mockApiService.search(
            query: 'reverend',
            source: 'novelfull',
            forceRefresh: false,
          )).called(1);
    });

    test('getChapters delegates to ApiService', () async {
      const chapterList = ChapterListResponse(
        sourceId: 'royalroad',
        novelUrl: 'https://royalroad.com/fiction/1',
        total: 2,
        chapters: [
          ChapterDirectoryItem(
              id: '1',
              title: 'Chapter 1',
              url: 'https://royalroad.com/ch1',
              chapterNumber: 1.0),
          ChapterDirectoryItem(
              id: '2',
              title: 'Chapter 2',
              url: 'https://royalroad.com/ch2',
              chapterNumber: 2.0),
        ],
      );

      when(() => mockApiService.getChapters(
            source: 'royalroad',
            novelUrl: 'https://royalroad.com/fiction/1',
            forceRefresh: false,
          )).thenAnswer((_) async => chapterList);

      final res = await repository.getChapters(
          'royalroad', 'https://royalroad.com/fiction/1');
      expect(res.total, equals(2));
      expect(res.chapters.length, equals(2));
    });

    test(
        'getChapterContent returns cached chapter from local SQLite if available',
        () async {
      // 1. Insert offline encrypted chapter in SQLite
      final envelope = await cryptoService.encryptChapter(
        paragraphs: ['Cached paragraph 1', 'Cached paragraph 2'],
        sourceId: 'novelfull',
        chapterUrl: 'https://novelfull.com/ri/ch-1.html',
      );

      await db.into(db.downloadedChapters).insert(
            DownloadedChaptersCompanion.insert(
              chapterUrl: 'https://novelfull.com/ri/ch-1.html',
              novelUrl: 'https://novelfull.com/reverend-insanity.html',
              sourceId: 'novelfull',
              chapterTitle: 'Chapter 1: Gu',
              chapterNumber: 1.0,
              encryptedPayload: Uint8List.fromList(envelope.ciphertext),
              nonce: Uint8List.fromList(envelope.nonce),
              authTag: Uint8List.fromList(envelope.authTag),
              downloadedAt: DateTime.now(),
            ),
          );

      // 2. Fetch chapter content via repository
      final result = await repository.getChapterContent(
        'novelfull',
        'https://novelfull.com/ri/ch-1.html',
      );

      // Verify returned from cache without calling ApiService
      expect(result.title, equals('Chapter 1: Gu'));
      expect(result.fromCache, isTrue);
      expect(result.elapsedMs, equals(0.0));
      expect(result.paragraphs,
          equals(['Cached paragraph 1', 'Cached paragraph 2']));
      verifyZeroInteractions(mockApiService);
    });

    test(
        'getChapterContent falls back to ApiService if chapter not cached locally',
        () async {
      const apiChapter = StandardizedChapter(
        title: 'Chapter 5: Breakthrough',
        chapterNumber: 5.0,
        paragraphs: ['Remote paragraph from backend'],
        sourceId: 'freewebnovel',
        fromCache: false,
      );

      when(() => mockApiService.getChapterContent(
            source: 'freewebnovel',
            chapterUrl: 'https://freewebnovel.com/ch-5',
            novelTitle: null,
          )).thenAnswer((_) async => apiChapter);

      final result = await repository.getChapterContent(
        'freewebnovel',
        'https://freewebnovel.com/ch-5',
      );

      expect(result.title, equals('Chapter 5: Breakthrough'));
      expect(result.fromCache, isFalse);
      expect(result.paragraphs, equals(['Remote paragraph from backend']));
      verify(() => mockApiService.getChapterContent(
            source: 'freewebnovel',
            chapterUrl: 'https://freewebnovel.com/ch-5',
            novelTitle: null,
          )).called(1);
    });

    test(
        'getLocalChapterContent returns cached chapter without calling network',
        () async {
      final envelope = await cryptoService.encryptChapter(
        paragraphs: ['Offline only paragraph'],
        sourceId: 'novelfull',
        chapterUrl: 'https://novelfull.com/ri/ch-2.html',
      );

      await db.into(db.downloadedChapters).insert(
            DownloadedChaptersCompanion.insert(
              chapterUrl: 'https://novelfull.com/ri/ch-2.html',
              novelUrl: 'https://novelfull.com/reverend-insanity.html',
              sourceId: 'novelfull',
              chapterTitle: 'Chapter 2: Hope Gu',
              chapterNumber: 2.0,
              encryptedPayload: Uint8List.fromList(envelope.ciphertext),
              nonce: Uint8List.fromList(envelope.nonce),
              authTag: Uint8List.fromList(envelope.authTag),
              downloadedAt: DateTime.now(),
            ),
          );

      final result = await repository.getLocalChapterContent(
        source: 'novelfull',
        chapterUrl: 'https://novelfull.com/ri/ch-2.html',
        novelUrl: 'https://novelfull.com/reverend-insanity.html',
      );

      expect(result.title, equals('Chapter 2: Hope Gu'));
      expect(result.paragraphs, equals(['Offline only paragraph']));
      expect(result.fromCache, isTrue);
      verifyZeroInteractions(mockApiService);
    });

    test(
        'getLocalChapterContent throws LocalChapterNotFoundException when missing',
        () async {
      expect(
        () => repository.getLocalChapterContent(
          source: 'novelfull',
          chapterUrl: 'https://novelfull.com/ri/ch-999.html',
          novelUrl: 'https://novelfull.com/reverend-insanity.html',
        ),
        throwsA(isA<LocalChapterNotFoundException>()),
      );
      verifyZeroInteractions(mockApiService);
    });

    test(
        'getLocalChapterContent throws ChapterIntegrityException when ciphertext/authTag tampered',
        () async {
      final envelope = await cryptoService.encryptChapter(
        paragraphs: ['Authentic content'],
        sourceId: 'novelfull',
        chapterUrl: 'https://novelfull.com/ri/ch-tampered.html',
      );

      // Tamper with the ciphertext
      final tamperedCiphertext = Uint8List.fromList(envelope.ciphertext);
      tamperedCiphertext[0] ^= 0xFF;

      await db.into(db.downloadedChapters).insert(
            DownloadedChaptersCompanion.insert(
              chapterUrl: 'https://novelfull.com/ri/ch-tampered.html',
              novelUrl: 'https://novelfull.com/reverend-insanity.html',
              sourceId: 'novelfull',
              chapterTitle: 'Tampered Chapter',
              chapterNumber: 3.0,
              encryptedPayload: tamperedCiphertext,
              nonce: Uint8List.fromList(envelope.nonce),
              authTag: Uint8List.fromList(envelope.authTag),
              downloadedAt: DateTime.now(),
            ),
          );

      expect(
        () => repository.getLocalChapterContent(
          source: 'novelfull',
          chapterUrl: 'https://novelfull.com/ri/ch-tampered.html',
          novelUrl: 'https://novelfull.com/reverend-insanity.html',
        ),
        throwsA(isA<ChapterIntegrityException>()),
      );
      verifyZeroInteractions(mockApiService);
    });
  });
}
