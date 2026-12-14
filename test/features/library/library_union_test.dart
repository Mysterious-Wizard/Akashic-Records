import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:web_reader_client/core/database/database.dart';
import 'package:web_reader_client/features/library/library_repository.dart';

class MockLibraryRepository extends Mock implements LibraryRepository {}

void main() {
  group('Library Union & Deduplication Tests', () {
    late MockLibraryRepository mockRepo;

    setUp(() {
      mockRepo = MockLibraryRepository();
    });

    test('libraryNovelsProvider unions saved novels and unbookmarked downloaded novels', () async {
      final now = DateTime.now();
      final savedNovels = [
        SavedNovel(
          id: 'novelfull_saved1',
          sourceId: 'novelfull',
          title: 'Saved Novel',
          novelUrl: 'https://novelfull.com/saved.html',
          coverUrl: 'https://img.com/saved.jpg',
          lastReadChapterUrl: null,
          lastReadChapterIndex: null,
          lastReadScrollOffset: 0.0,
          totalChapters: 100,
          savedAt: now,
          updatedAt: now,
        ),
      ];

      final downloadedSummaries = [
        // One for the saved novel (should be merged, not duplicated)
        DownloadedNovelSummary(
          sourceId: 'novelfull',
          novelUrl: 'https://novelfull.com/saved.html/',
          count: 10,
          lastChapterTitle: 'Chapter 10',
          lastDownloadedAt: now,
        ),
        // One for an unbookmarked downloaded novel
        DownloadedNovelSummary(
          sourceId: 'royalroad',
          novelUrl: 'https://royalroad.com/fiction/123/unbookmarked/',
          count: 5,
          lastChapterTitle: 'Chapter 5',
          lastDownloadedAt: now,
        ),
      ];

      when(() => mockRepo.watchSavedNovels()).thenAnswer((_) => Stream.value(savedNovels));
      when(() => mockRepo.watchDownloadedNovelsSummary()).thenAnswer((_) => Stream.value(downloadedSummaries));
      when(() => mockRepo.watchDownloadedNovelUrls()).thenAnswer((_) => Stream.value(<String>{}));
      when(() => mockRepo.watchOngoingReading()).thenAnswer((_) => Stream.value([]));
      when(() => mockRepo.getCachedNovelMetadata(any(), any())).thenReturn(null);
      when(() => mockRepo.extractTitleFromUrl(any())).thenReturn('Unbookmarked');

      final container = ProviderContainer(
        overrides: [
          libraryRepositoryProvider.overrideWithValue(mockRepo),
          savedNovelsStreamProvider.overrideWith((ref) => Stream.value(savedNovels)),
          downloadedNovelsSummaryStreamProvider.overrideWith((ref) => Stream.value(downloadedSummaries)),
          downloadedNovelUrlsStreamProvider.overrideWith((ref) => Stream.value(<String>{})),
          ongoingReadingStreamProvider.overrideWith((ref) => Stream.value([])),
        ],
      );

      await container.read(savedNovelsStreamProvider.future);
      await container.read(downloadedNovelsSummaryStreamProvider.future);
      await container.read(downloadedNovelUrlsStreamProvider.future);
      await container.read(ongoingReadingStreamProvider.future);

      final asyncList = container.read(libraryNovelsProvider);
      expect(asyncList.hasValue, isTrue);
      final list = asyncList.value!;

      // Deduplicated to exactly 2 entries (saved novel deduplicated despite trailing slash)
      expect(list.length, equals(2));

      // First entry: saved novel with downloaded count enriched
      final savedItem = list.firstWhere((n) => n.title == 'Saved Novel');
      expect(savedItem.isSaved, isTrue);
      expect(savedItem.isDownloaded, isTrue);
      expect(savedItem.downloadedCount, equals(10));

      // Second entry: unbookmarked downloaded novel
      final downloadedItem = list.firstWhere((n) => n.sourceId == 'royalroad');
      expect(downloadedItem.isSaved, isFalse); // NOT automatically bookmarked!
      expect(downloadedItem.isDownloaded, isTrue);
      expect(downloadedItem.downloadedCount, equals(5));

      container.dispose();
    });
  });
}
