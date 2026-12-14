import 'package:flutter_test/flutter_test.dart';
import 'package:web_reader_client/core/models/chapter_directory_item.dart';
import 'package:web_reader_client/core/models/ingest_payloads.dart';
import 'package:web_reader_client/core/models/novel_search_result.dart';
import 'package:web_reader_client/core/models/source_item.dart';
import 'package:web_reader_client/core/models/standardized_chapter.dart';

void main() {
  group('Domain Models Serialization Tests', () {
    test('SourceItem serialization', () {
      final json = {
        'id': 'novelfire',
        'name': 'NovelFire',
        'base_url': 'https://novelfire.net',
        'enabled': true,
      };

      final source = SourceItem.fromJson(json);
      expect(source.id, equals('novelfire'));
      expect(source.name, equals('NovelFire'));
      expect(source.baseUrl, equals('https://novelfire.net'));
      expect(source.enabled, isTrue);
      expect(source.toJson(), equals(json));
    });

    test('NovelSearchResult and SearchResponse serialization', () {
      final json = {
        'query': 'shadow slave',
        'total': 1,
        'results': [
          {
            'id': 'shadow-slave-1',
            'title': 'Shadow Slave',
            'url': 'https://novelfull.com/shadow-slave.html',
            'cover_url': 'https://novelfull.com/covers/ss.jpg',
            'source_id': 'novelfull',
            'latest_chapter': 'Chapter 1500',
          }
        ],
        'from_cache': true,
        'elapsed_ms': 4.5,
      };

      final response = SearchResponse.fromJson(json);
      expect(response.query, equals('shadow slave'));
      expect(response.total, equals(1));
      expect(response.fromCache, isTrue);
      expect(response.elapsedMs, equals(4.5));
      expect(response.results.first.title, equals('Shadow Slave'));
      expect(response.results.first.sourceId, equals('novelfull'));
      expect(response.toJson(), equals(json));
    });

    test('ChapterDirectoryItem and ChapterListResponse serialization', () {
      final json = {
        'source_id': 'royalroad',
        'novel_url': 'https://www.royalroad.com/fiction/12345/novel',
        'total': 2,
        'chapters': [
          {
            'id': 'ch-1',
            'title': 'Chapter 1: The Beginning',
            'url': 'https://www.royalroad.com/fiction/12345/novel/chapter/1',
            'chapter_number': 1.0,
          },
          {
            'id': 'ch-2',
            'title': 'Chapter 2: The Next Step',
            'url': 'https://www.royalroad.com/fiction/12345/novel/chapter/2',
            'chapter_number': 2.0,
          }
        ],
        'from_cache': false,
        'elapsed_ms': 120.0,
      };

      final response = ChapterListResponse.fromJson(json);
      expect(response.sourceId, equals('royalroad'));
      expect(response.total, equals(2));
      expect(response.chapters.length, equals(2));
      expect(response.chapters[0].chapterNumber, equals(1.0));
      expect(response.toJson(), equals(json));
    });

    test('StandardizedChapter serialization', () {
      final json = {
        'title': 'Chapter 42: The Answer',
        'chapter_number': 42.0,
        'paragraphs': [
          'It was a dark and stormy night.',
          'The console blinked silently in the dark room.'
        ],
        'prev_chapter_url': 'https://source.com/ch41',
        'next_chapter_url': 'https://source.com/ch43',
        'source_id': 'wuxiaworld',
        'from_cache': true,
        'elapsed_ms': 1.2,
      };

      final chapter = StandardizedChapter.fromJson(json);
      expect(chapter.title, equals('Chapter 42: The Answer'));
      expect(chapter.paragraphs.length, equals(2));
      expect(chapter.chapterNumber, equals(42.0));
      expect(chapter.fromCache, isTrue);
      expect(chapter.toJson(), equals(json));
    });

    test('Ingest payloads serialization', () {
      final chapterReqJson = {
        'source_id': 'novelfire',
        'chapter_url': 'https://novelfire.net/book/chapter-1',
        'raw_html': '<html><body><p>Content</p></body></html>',
        'novel_title': 'Lord of the Mysteries',
      };

      final chapterReq = IngestChapterRequest.fromJson(chapterReqJson);
      expect(chapterReq.sourceId, equals('novelfire'));
      expect(chapterReq.chapterUrl,
          equals('https://novelfire.net/book/chapter-1'));
      expect(chapterReq.rawHtml, contains('<p>Content</p>'));
      expect(chapterReq.novelTitle, equals('Lord of the Mysteries'));
      expect(chapterReq.toJson(), equals(chapterReqJson));

      final listReqJson = {
        'source_id': 'freewebnovel',
        'novel_url': 'https://freewebnovel.com/novel-directory',
        'raw_html': '<html><body>Directory list</body></html>',
        'title': 'Novel Directory',
      };

      final listReq = IngestChapterListRequest.fromJson(listReqJson);
      expect(listReq.sourceId, equals('freewebnovel'));
      expect(listReq.title, equals('Novel Directory'));
      expect(listReq.toJson(), equals(listReqJson));
    });
  });
}
