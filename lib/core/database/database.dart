import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

class SavedNovels extends Table {
  TextColumn get id => text()();
  TextColumn get sourceId => text()();
  TextColumn get title => text()();
  TextColumn get novelUrl => text()();
  TextColumn get coverUrl => text().nullable()();
  TextColumn get lastReadChapterUrl => text().nullable()();
  RealColumn get lastReadChapterIndex => real().nullable()();
  RealColumn get lastReadScrollOffset =>
      real().withDefault(const Constant(0.0))();
  IntColumn get totalChapters => integer().withDefault(const Constant(0))();
  DateTimeColumn get savedAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'downloaded_chapters_novel_url_idx', columns: {#novelUrl})
class DownloadedChapters extends Table {
  TextColumn get chapterUrl => text()();
  TextColumn get novelUrl => text()();
  TextColumn get sourceId => text()();
  TextColumn get chapterTitle => text()();
  RealColumn get chapterNumber => real()();
  // Encrypted-then-compressed binary envelope at rest (AES-256-GCM + Gzip)
  BlobColumn get encryptedPayload => blob()();
  BlobColumn get nonce => blob()();
  BlobColumn get authTag => blob()();
  TextColumn get prevChapterUrl => text().nullable()();
  TextColumn get nextChapterUrl => text().nullable()();
  DateTimeColumn get downloadedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {chapterUrl};
}

@TableIndex(name: 'reading_progress_last_read_at_idx', columns: {#lastReadAt})
class ReadingProgress extends Table {
  TextColumn get sourceId => text()();
  TextColumn get novelUrl => text()();
  TextColumn get novelTitle => text().withDefault(const Constant(''))();
  TextColumn get coverUrl => text().nullable()();
  TextColumn get chapterUrl => text()();
  TextColumn get chapterTitle => text().nullable()();
  RealColumn get chapterNumber => real().nullable()();
  IntColumn get paragraphIndex => integer().withDefault(const Constant(0))();
  IntColumn get paragraphOffset => integer().withDefault(const Constant(0))();
  RealColumn get scrollOffset => real().withDefault(const Constant(0.0))();
  DateTimeColumn get lastReadAt => dateTime()();

  @override
  Set<Column> get primaryKey => {sourceId, novelUrl};
}

@DriftDatabase(tables: [SavedNovels, DownloadedChapters, ReadingProgress])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(readingProgress);
            // Backfill legacy progress from saved_novels
            final legacyRows = await customSelect(
              'SELECT source_id, novel_url, title, cover_url, '
              'last_read_chapter_url, last_read_chapter_index, '
              'last_read_scroll_offset, updated_at '
              'FROM saved_novels '
              "WHERE last_read_chapter_url IS NOT NULL AND TRIM(last_read_chapter_url) != ''",
            ).get();

            for (final row in legacyRows) {
              final rawChUrl =
                  row.readNullable<String>('last_read_chapter_url')?.trim();
              if (rawChUrl == null || rawChUrl.isEmpty) continue;

              final sId = row.read<String>('source_id');
              final nUrl = row.read<String>('novel_url');
              final nTitle = row.read<String>('title');
              final cCover = row.readNullable<String>('cover_url');
              final chNum = row.readNullable<double>('last_read_chapter_index');
              final sOffset =
                  row.readNullable<double>('last_read_scroll_offset') ?? 0.0;
              final uAt =
                  row.readNullable<DateTime>('updated_at') ?? DateTime.now();

              await into(readingProgress).insertOnConflictUpdate(
                ReadingProgressCompanion.insert(
                  sourceId: sId,
                  novelUrl: nUrl,
                  novelTitle: Value(nTitle),
                  coverUrl: Value(cCover),
                  chapterUrl: rawChUrl,
                  chapterNumber: Value(chNum),
                  scrollOffset: Value(sOffset),
                  lastReadAt: uAt,
                ),
              );
            }
          }
          if (from < 3) {
            // Drop old plaintext downloaded_chapters table and recreate with encrypted BLOBs
            await m.deleteTable('downloaded_chapters');
            await m.createTable(downloadedChapters);
          }
        },
      );

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'web_reader.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
