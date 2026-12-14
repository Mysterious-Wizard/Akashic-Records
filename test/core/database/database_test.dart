import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart';
import 'package:web_reader_client/core/database/database.dart';
import 'package:web_reader_client/core/services/chapter_crypto_service.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Drift SQLite Database Tests', () {
    test('insert and read SavedNovels', () async {
      final now = DateTime.now();

      await db.into(db.savedNovels).insert(
            SavedNovelsCompanion.insert(
              id: 'novel_hash_123',
              sourceId: 'novelfull',
              title: 'Reverend Insanity',
              novelUrl: 'https://novelfull.com/reverend-insanity.html',
              coverUrl: const Value('https://novelfull.com/ri.jpg'),
              savedAt: now,
              updatedAt: now,
            ),
          );

      final novels = await db.select(db.savedNovels).get();
      expect(novels.length, equals(1));
      final novel = novels.first;
      expect(novel.id, equals('novel_hash_123'));
      expect(novel.title, equals('Reverend Insanity'));
      expect(novel.lastReadScrollOffset, equals(0.0));
      expect(novel.totalChapters, equals(0));
      expect(novel.coverUrl, equals('https://novelfull.com/ri.jpg'));
    });

    test('update reading progress in SavedNovels', () async {
      final now = DateTime.now();

      await db.into(db.savedNovels).insert(
            SavedNovelsCompanion.insert(
              id: 'novel_hash_456',
              sourceId: 'royalroad',
              title: 'Mother of Learning',
              novelUrl: 'https://royalroad.com/fiction/1234',
              savedAt: now,
              updatedAt: now,
            ),
          );

      // Update progress
      await (db.update(db.savedNovels)
            ..where((t) => t.id.equals('novel_hash_456')))
          .write(
        const SavedNovelsCompanion(
          lastReadChapterUrl:
              Value('https://royalroad.com/fiction/1234/chapter-10'),
          lastReadChapterIndex: Value(10.0),
          lastReadScrollOffset: Value(450.5),
        ),
      );

      final updated = await (db.select(db.savedNovels)
            ..where((t) => t.id.equals('novel_hash_456')))
          .getSingle();

      expect(updated.lastReadChapterIndex, equals(10.0));
      expect(updated.lastReadScrollOffset, equals(450.5));
      expect(
        updated.lastReadChapterUrl,
        equals('https://royalroad.com/fiction/1234/chapter-10'),
      );
    });

    test('insert and read DownloadedChapters with encrypted payload and auth tag', () async {
      final now = DateTime.now();
      final cryptoService = ChapterCryptoService(masterKeyBytes: List.generate(32, (i) => i));
      final paragraphs = ['Line 1', 'Line 2', 'Line 3'];

      final envelope = await cryptoService.encryptChapter(
        paragraphs: paragraphs,
        sourceId: 'novelfire',
        chapterUrl: 'https://novelfire.net/ch-1',
      );

      await db.into(db.downloadedChapters).insert(
            DownloadedChaptersCompanion.insert(
              chapterUrl: 'https://novelfire.net/ch-1',
              novelUrl: 'https://novelfire.net/novel-1',
              sourceId: 'novelfire',
              chapterTitle: 'Chapter 1: The Beginning',
              chapterNumber: 1.0,
              encryptedPayload: Uint8List.fromList(envelope.ciphertext),
              nonce: Uint8List.fromList(envelope.nonce),
              authTag: Uint8List.fromList(envelope.authTag),
              prevChapterUrl: const Value(null),
              nextChapterUrl: const Value('https://novelfire.net/ch-2'),
              downloadedAt: now,
            ),
          );

      final downloaded = await (db.select(db.downloadedChapters)
            ..where((t) => t.novelUrl.equals('https://novelfire.net/novel-1')))
          .get();

      expect(downloaded.length, equals(1));
      final ch = downloaded.first;
      expect(ch.chapterTitle, equals('Chapter 1: The Beginning'));
      expect(ch.chapterNumber, equals(1.0));
      expect(ch.encryptedPayload, isNotEmpty);
      expect(ch.authTag.length, equals(16));
      expect(ch.nextChapterUrl, equals('https://novelfire.net/ch-2'));

      final decrypted = await cryptoService.decryptChapter(
        ciphertext: ch.encryptedPayload,
        nonce: ch.nonce,
        authTag: ch.authTag,
        sourceId: ch.sourceId,
        chapterUrl: ch.chapterUrl,
      );
      expect(decrypted, equals(paragraphs));
    });

    test('ReadingProgress insert, read, and upsert', () async {
      final now = DateTime.now();

      await db.into(db.readingProgress).insert(
            ReadingProgressCompanion.insert(
              sourceId: 'novelfull',
              novelUrl: 'https://novelfull.com/novel-1',
              novelTitle: const Value('Novel One'),
              chapterUrl: 'https://novelfull.com/novel-1/ch-1',
              chapterTitle: const Value('Chapter 1'),
              chapterNumber: const Value(1.0),
              paragraphIndex: const Value(3),
              paragraphOffset: const Value(12),
              scrollOffset: const Value(120.0),
              lastReadAt: now,
            ),
          );

      final progressList = await db.select(db.readingProgress).get();
      expect(progressList.length, equals(1));
      final p1 = progressList.first;
      expect(p1.sourceId, equals('novelfull'));
      expect(p1.novelUrl, equals('https://novelfull.com/novel-1'));
      expect(p1.chapterUrl, equals('https://novelfull.com/novel-1/ch-1'));
      expect(p1.paragraphIndex, equals(3));
      expect(p1.paragraphOffset, equals(12));
      expect(p1.scrollOffset, equals(120.0));

      // Upsert on conflict
      final later = now.add(const Duration(hours: 1));
      await db.into(db.readingProgress).insertOnConflictUpdate(
            ReadingProgressCompanion.insert(
              sourceId: 'novelfull',
              novelUrl: 'https://novelfull.com/novel-1',
              novelTitle: const Value('Novel One'),
              chapterUrl: 'https://novelfull.com/novel-1/ch-2',
              chapterTitle: const Value('Chapter 2'),
              chapterNumber: const Value(2.0),
              paragraphIndex: const Value(5),
              paragraphOffset: const Value(0),
              scrollOffset: const Value(200.0),
              lastReadAt: later,
            ),
          );

      final updatedList = await db.select(db.readingProgress).get();
      expect(updatedList.length, equals(1));
      final p2 = updatedList.first;
      expect(p2.chapterUrl, equals('https://novelfull.com/novel-1/ch-2'));
      expect(p2.chapterNumber, equals(2.0));
      expect(p2.paragraphIndex, equals(5));
    });

    test(
        'schema v1 to v3 migration preserves saved novels and creates encrypted downloaded chapters and reading progress',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('drift_mig_');
      final dbFile = File(p.join(tempDir.path, 'v1_fixture.sqlite'));

      try {
        // Step 1: Initialize database with schema version 1 fixture using sqlite3
        final rawDb = sqlite3.open(dbFile.path);
        rawDb.execute(
          'CREATE TABLE saved_novels ('
          'id TEXT NOT NULL PRIMARY KEY, '
          'source_id TEXT NOT NULL, '
          'title TEXT NOT NULL, '
          'novel_url TEXT NOT NULL, '
          'cover_url TEXT, '
          'last_read_chapter_url TEXT, '
          'last_read_chapter_index REAL, '
          'last_read_scroll_offset REAL NOT NULL DEFAULT 0.0, '
          'total_chapters INTEGER NOT NULL DEFAULT 0, '
          'saved_at INTEGER NOT NULL, '
          'updated_at INTEGER NOT NULL'
          ');',
        );
        rawDb.execute(
          'CREATE TABLE downloaded_chapters ('
          'chapter_url TEXT NOT NULL PRIMARY KEY, '
          'novel_url TEXT NOT NULL, '
          'source_id TEXT NOT NULL, '
          'chapter_title TEXT NOT NULL, '
          'chapter_number REAL NOT NULL, '
          'paragraphs_json TEXT NOT NULL, '
          'prev_chapter_url TEXT, '
          'next_chapter_url TEXT, '
          'downloaded_at INTEGER NOT NULL'
          ');',
        );
        rawDb.execute(
          'CREATE INDEX downloaded_chapters_novel_url_idx ON downloaded_chapters (novel_url);',
        );
        rawDb.execute('PRAGMA user_version = 1;');

        final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        // Insert v1 SavedNovels with valid, null, empty string, and whitespace legacy URLs
        rawDb.execute(
          "INSERT INTO saved_novels (id, source_id, title, novel_url, cover_url, last_read_chapter_url, last_read_chapter_index, last_read_scroll_offset, total_chapters, saved_at, updated_at) "
          "VALUES ('novel_1', 'novelfull', 'V1 Valid Novel', 'https://novelfull.com/v1', 'https://novelfull.com/cover.jpg', 'https://novelfull.com/v1/ch-5', 5.0, 350.0, 100, $nowSec, $nowSec);",
        );
        rawDb.execute(
          "INSERT INTO saved_novels (id, source_id, title, novel_url, cover_url, last_read_chapter_url, last_read_chapter_index, last_read_scroll_offset, total_chapters, saved_at, updated_at) "
          "VALUES ('novel_2', 'novelfull', 'V1 Null Progress Novel', 'https://novelfull.com/v2', NULL, NULL, NULL, 0.0, 50, $nowSec, $nowSec);",
        );
        rawDb.execute(
          "INSERT INTO saved_novels (id, source_id, title, novel_url, cover_url, last_read_chapter_url, last_read_chapter_index, last_read_scroll_offset, total_chapters, saved_at, updated_at) "
          "VALUES ('novel_3', 'novelfull', 'V1 Empty URL Novel', 'https://novelfull.com/v3', NULL, '', NULL, 0.0, 10, $nowSec, $nowSec);",
        );
        rawDb.execute(
          "INSERT INTO saved_novels (id, source_id, title, novel_url, cover_url, last_read_chapter_url, last_read_chapter_index, last_read_scroll_offset, total_chapters, saved_at, updated_at) "
          "VALUES ('novel_4', 'novelfull', 'V1 Whitespace URL Novel', 'https://novelfull.com/v4', NULL, '   ', NULL, 0.0, 20, $nowSec, $nowSec);",
        );

        // Insert v1 DownloadedChapter
        rawDb.execute(
          "INSERT INTO downloaded_chapters (chapter_url, novel_url, source_id, chapter_title, chapter_number, paragraphs_json, prev_chapter_url, next_chapter_url, downloaded_at) "
          "VALUES ('https://novelfull.com/v1/ch-5', 'https://novelfull.com/v1', 'novelfull', 'Chapter 5', 5.0, '[\"V1 paragraph 1\",\"V1 paragraph 2\"]', NULL, NULL, $nowSec);",
        );
        rawDb.dispose();

        // Step 2: Open with AppDatabase (schemaVersion 3) to trigger migration
        final migratedDb = AppDatabase(NativeDatabase(dbFile));

        // Verify SavedNovels preserved (all 4 rows still present)
        final saved = await migratedDb.select(migratedDb.savedNovels).get();
        expect(saved.length, equals(4));
        expect(saved.any((n) => n.id == 'novel_1'), isTrue);
        expect(saved.any((n) => n.id == 'novel_2'), isTrue);
        expect(saved.any((n) => n.id == 'novel_3'), isTrue);
        expect(saved.any((n) => n.id == 'novel_4'), isTrue);

        // Verify DownloadedChapters recreated with schema v3 (empty table)
        final downloads =
            await migratedDb.select(migratedDb.downloadedChapters).get();
        expect(downloads.length, equals(0));

        // Verify ReadingProgress created and ONLY valid progress backfilled
        final progress =
            await migratedDb.select(migratedDb.readingProgress).get();
        expect(progress.length, equals(1));
        final pRow = progress.first;
        expect(pRow.sourceId, equals('novelfull'));
        expect(pRow.novelUrl, equals('https://novelfull.com/v1'));
        expect(pRow.novelTitle, equals('V1 Valid Novel'));
        expect(pRow.chapterUrl, equals('https://novelfull.com/v1/ch-5'));
        expect(pRow.chapterNumber, equals(5.0));
        expect(pRow.scrollOffset, equals(350.0));

        await migratedDb.close();
      } finally {
        await Future.delayed(const Duration(milliseconds: 100));
        try {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        } catch (_) {}
      }
    });

    test('file-backed SQLite persistence survives database close and reopen',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('drift_file_test_');
      final dbFile = File(p.join(tempDir.path, 'persistence_test.sqlite'));

      try {
        final timestamp = DateTime(2026, 10, 17, 14, 30);

        // Session 1: Write ReadingProgress
        final db1 = AppDatabase(NativeDatabase(dbFile));
        await db1.into(db1.readingProgress).insert(
              ReadingProgressCompanion.insert(
                sourceId: 'royalroad',
                novelUrl: 'https://royalroad.com/fiction/9999',
                novelTitle: const Value('Persistent Novel'),
                coverUrl: const Value('https://royalroad.com/cover.png'),
                chapterUrl: 'https://royalroad.com/fiction/9999/chapter-42',
                chapterTitle: const Value('Chapter 42: The Answer'),
                chapterNumber: const Value(42.0),
                paragraphIndex: const Value(7),
                paragraphOffset: const Value(15),
                scrollOffset: const Value(580.5),
                lastReadAt: timestamp,
              ),
            );
        await db1.close();

        // Session 2: Reopen same database file
        final db2 = AppDatabase(NativeDatabase(dbFile));
        final records = await db2.select(db2.readingProgress).get();
        expect(records.length, equals(1));
        final rec = records.first;
        expect(rec.sourceId, equals('royalroad'));
        expect(rec.novelUrl, equals('https://royalroad.com/fiction/9999'));
        expect(rec.novelTitle, equals('Persistent Novel'));
        expect(rec.coverUrl, equals('https://royalroad.com/cover.png'));
        expect(rec.chapterUrl,
            equals('https://royalroad.com/fiction/9999/chapter-42'));
        expect(rec.chapterTitle, equals('Chapter 42: The Answer'));
        expect(rec.chapterNumber, equals(42.0));
        expect(rec.paragraphIndex, equals(7));
        expect(rec.paragraphOffset, equals(15));
        expect(rec.scrollOffset, equals(580.5));
        expect(rec.lastReadAt.year, equals(2026));
        expect(rec.lastReadAt.month, equals(10));
        expect(rec.lastReadAt.day, equals(17));

        await db2.close();
      } finally {
        await Future.delayed(const Duration(milliseconds: 100));
        try {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        } catch (_) {}
      }
    });
  });
}
