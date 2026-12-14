// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SavedNovelsTable extends SavedNovels
    with TableInfo<$SavedNovelsTable, SavedNovel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedNovelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceIdMeta =
      const VerificationMeta('sourceId');
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
      'source_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _novelUrlMeta =
      const VerificationMeta('novelUrl');
  @override
  late final GeneratedColumn<String> novelUrl = GeneratedColumn<String>(
      'novel_url', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _coverUrlMeta =
      const VerificationMeta('coverUrl');
  @override
  late final GeneratedColumn<String> coverUrl = GeneratedColumn<String>(
      'cover_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastReadChapterUrlMeta =
      const VerificationMeta('lastReadChapterUrl');
  @override
  late final GeneratedColumn<String> lastReadChapterUrl =
      GeneratedColumn<String>('last_read_chapter_url', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastReadChapterIndexMeta =
      const VerificationMeta('lastReadChapterIndex');
  @override
  late final GeneratedColumn<double> lastReadChapterIndex =
      GeneratedColumn<double>('last_read_chapter_index', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _lastReadScrollOffsetMeta =
      const VerificationMeta('lastReadScrollOffset');
  @override
  late final GeneratedColumn<double> lastReadScrollOffset =
      GeneratedColumn<double>('last_read_scroll_offset', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _totalChaptersMeta =
      const VerificationMeta('totalChapters');
  @override
  late final GeneratedColumn<int> totalChapters = GeneratedColumn<int>(
      'total_chapters', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _savedAtMeta =
      const VerificationMeta('savedAt');
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
      'saved_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        sourceId,
        title,
        novelUrl,
        coverUrl,
        lastReadChapterUrl,
        lastReadChapterIndex,
        lastReadScrollOffset,
        totalChapters,
        savedAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_novels';
  @override
  VerificationContext validateIntegrity(Insertable<SavedNovel> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(_sourceIdMeta,
          sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta));
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('novel_url')) {
      context.handle(_novelUrlMeta,
          novelUrl.isAcceptableOrUnknown(data['novel_url']!, _novelUrlMeta));
    } else if (isInserting) {
      context.missing(_novelUrlMeta);
    }
    if (data.containsKey('cover_url')) {
      context.handle(_coverUrlMeta,
          coverUrl.isAcceptableOrUnknown(data['cover_url']!, _coverUrlMeta));
    }
    if (data.containsKey('last_read_chapter_url')) {
      context.handle(
          _lastReadChapterUrlMeta,
          lastReadChapterUrl.isAcceptableOrUnknown(
              data['last_read_chapter_url']!, _lastReadChapterUrlMeta));
    }
    if (data.containsKey('last_read_chapter_index')) {
      context.handle(
          _lastReadChapterIndexMeta,
          lastReadChapterIndex.isAcceptableOrUnknown(
              data['last_read_chapter_index']!, _lastReadChapterIndexMeta));
    }
    if (data.containsKey('last_read_scroll_offset')) {
      context.handle(
          _lastReadScrollOffsetMeta,
          lastReadScrollOffset.isAcceptableOrUnknown(
              data['last_read_scroll_offset']!, _lastReadScrollOffsetMeta));
    }
    if (data.containsKey('total_chapters')) {
      context.handle(
          _totalChaptersMeta,
          totalChapters.isAcceptableOrUnknown(
              data['total_chapters']!, _totalChaptersMeta));
    }
    if (data.containsKey('saved_at')) {
      context.handle(_savedAtMeta,
          savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta));
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedNovel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedNovel(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      sourceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      novelUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}novel_url'])!,
      coverUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cover_url']),
      lastReadChapterUrl: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_read_chapter_url']),
      lastReadChapterIndex: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}last_read_chapter_index']),
      lastReadScrollOffset: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}last_read_scroll_offset'])!,
      totalChapters: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_chapters'])!,
      savedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}saved_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SavedNovelsTable createAlias(String alias) {
    return $SavedNovelsTable(attachedDatabase, alias);
  }
}

class SavedNovel extends DataClass implements Insertable<SavedNovel> {
  final String id;
  final String sourceId;
  final String title;
  final String novelUrl;
  final String? coverUrl;
  final String? lastReadChapterUrl;
  final double? lastReadChapterIndex;
  final double lastReadScrollOffset;
  final int totalChapters;
  final DateTime savedAt;
  final DateTime updatedAt;
  const SavedNovel(
      {required this.id,
      required this.sourceId,
      required this.title,
      required this.novelUrl,
      this.coverUrl,
      this.lastReadChapterUrl,
      this.lastReadChapterIndex,
      required this.lastReadScrollOffset,
      required this.totalChapters,
      required this.savedAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source_id'] = Variable<String>(sourceId);
    map['title'] = Variable<String>(title);
    map['novel_url'] = Variable<String>(novelUrl);
    if (!nullToAbsent || coverUrl != null) {
      map['cover_url'] = Variable<String>(coverUrl);
    }
    if (!nullToAbsent || lastReadChapterUrl != null) {
      map['last_read_chapter_url'] = Variable<String>(lastReadChapterUrl);
    }
    if (!nullToAbsent || lastReadChapterIndex != null) {
      map['last_read_chapter_index'] = Variable<double>(lastReadChapterIndex);
    }
    map['last_read_scroll_offset'] = Variable<double>(lastReadScrollOffset);
    map['total_chapters'] = Variable<int>(totalChapters);
    map['saved_at'] = Variable<DateTime>(savedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SavedNovelsCompanion toCompanion(bool nullToAbsent) {
    return SavedNovelsCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      title: Value(title),
      novelUrl: Value(novelUrl),
      coverUrl: coverUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(coverUrl),
      lastReadChapterUrl: lastReadChapterUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadChapterUrl),
      lastReadChapterIndex: lastReadChapterIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadChapterIndex),
      lastReadScrollOffset: Value(lastReadScrollOffset),
      totalChapters: Value(totalChapters),
      savedAt: Value(savedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SavedNovel.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedNovel(
      id: serializer.fromJson<String>(json['id']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      title: serializer.fromJson<String>(json['title']),
      novelUrl: serializer.fromJson<String>(json['novelUrl']),
      coverUrl: serializer.fromJson<String?>(json['coverUrl']),
      lastReadChapterUrl:
          serializer.fromJson<String?>(json['lastReadChapterUrl']),
      lastReadChapterIndex:
          serializer.fromJson<double?>(json['lastReadChapterIndex']),
      lastReadScrollOffset:
          serializer.fromJson<double>(json['lastReadScrollOffset']),
      totalChapters: serializer.fromJson<int>(json['totalChapters']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sourceId': serializer.toJson<String>(sourceId),
      'title': serializer.toJson<String>(title),
      'novelUrl': serializer.toJson<String>(novelUrl),
      'coverUrl': serializer.toJson<String?>(coverUrl),
      'lastReadChapterUrl': serializer.toJson<String?>(lastReadChapterUrl),
      'lastReadChapterIndex': serializer.toJson<double?>(lastReadChapterIndex),
      'lastReadScrollOffset': serializer.toJson<double>(lastReadScrollOffset),
      'totalChapters': serializer.toJson<int>(totalChapters),
      'savedAt': serializer.toJson<DateTime>(savedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SavedNovel copyWith(
          {String? id,
          String? sourceId,
          String? title,
          String? novelUrl,
          Value<String?> coverUrl = const Value.absent(),
          Value<String?> lastReadChapterUrl = const Value.absent(),
          Value<double?> lastReadChapterIndex = const Value.absent(),
          double? lastReadScrollOffset,
          int? totalChapters,
          DateTime? savedAt,
          DateTime? updatedAt}) =>
      SavedNovel(
        id: id ?? this.id,
        sourceId: sourceId ?? this.sourceId,
        title: title ?? this.title,
        novelUrl: novelUrl ?? this.novelUrl,
        coverUrl: coverUrl.present ? coverUrl.value : this.coverUrl,
        lastReadChapterUrl: lastReadChapterUrl.present
            ? lastReadChapterUrl.value
            : this.lastReadChapterUrl,
        lastReadChapterIndex: lastReadChapterIndex.present
            ? lastReadChapterIndex.value
            : this.lastReadChapterIndex,
        lastReadScrollOffset: lastReadScrollOffset ?? this.lastReadScrollOffset,
        totalChapters: totalChapters ?? this.totalChapters,
        savedAt: savedAt ?? this.savedAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SavedNovel copyWithCompanion(SavedNovelsCompanion data) {
    return SavedNovel(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      title: data.title.present ? data.title.value : this.title,
      novelUrl: data.novelUrl.present ? data.novelUrl.value : this.novelUrl,
      coverUrl: data.coverUrl.present ? data.coverUrl.value : this.coverUrl,
      lastReadChapterUrl: data.lastReadChapterUrl.present
          ? data.lastReadChapterUrl.value
          : this.lastReadChapterUrl,
      lastReadChapterIndex: data.lastReadChapterIndex.present
          ? data.lastReadChapterIndex.value
          : this.lastReadChapterIndex,
      lastReadScrollOffset: data.lastReadScrollOffset.present
          ? data.lastReadScrollOffset.value
          : this.lastReadScrollOffset,
      totalChapters: data.totalChapters.present
          ? data.totalChapters.value
          : this.totalChapters,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedNovel(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('title: $title, ')
          ..write('novelUrl: $novelUrl, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('lastReadChapterUrl: $lastReadChapterUrl, ')
          ..write('lastReadChapterIndex: $lastReadChapterIndex, ')
          ..write('lastReadScrollOffset: $lastReadScrollOffset, ')
          ..write('totalChapters: $totalChapters, ')
          ..write('savedAt: $savedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      sourceId,
      title,
      novelUrl,
      coverUrl,
      lastReadChapterUrl,
      lastReadChapterIndex,
      lastReadScrollOffset,
      totalChapters,
      savedAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedNovel &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.title == this.title &&
          other.novelUrl == this.novelUrl &&
          other.coverUrl == this.coverUrl &&
          other.lastReadChapterUrl == this.lastReadChapterUrl &&
          other.lastReadChapterIndex == this.lastReadChapterIndex &&
          other.lastReadScrollOffset == this.lastReadScrollOffset &&
          other.totalChapters == this.totalChapters &&
          other.savedAt == this.savedAt &&
          other.updatedAt == this.updatedAt);
}

class SavedNovelsCompanion extends UpdateCompanion<SavedNovel> {
  final Value<String> id;
  final Value<String> sourceId;
  final Value<String> title;
  final Value<String> novelUrl;
  final Value<String?> coverUrl;
  final Value<String?> lastReadChapterUrl;
  final Value<double?> lastReadChapterIndex;
  final Value<double> lastReadScrollOffset;
  final Value<int> totalChapters;
  final Value<DateTime> savedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SavedNovelsCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.title = const Value.absent(),
    this.novelUrl = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.lastReadChapterUrl = const Value.absent(),
    this.lastReadChapterIndex = const Value.absent(),
    this.lastReadScrollOffset = const Value.absent(),
    this.totalChapters = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedNovelsCompanion.insert({
    required String id,
    required String sourceId,
    required String title,
    required String novelUrl,
    this.coverUrl = const Value.absent(),
    this.lastReadChapterUrl = const Value.absent(),
    this.lastReadChapterIndex = const Value.absent(),
    this.lastReadScrollOffset = const Value.absent(),
    this.totalChapters = const Value.absent(),
    required DateTime savedAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        sourceId = Value(sourceId),
        title = Value(title),
        novelUrl = Value(novelUrl),
        savedAt = Value(savedAt),
        updatedAt = Value(updatedAt);
  static Insertable<SavedNovel> custom({
    Expression<String>? id,
    Expression<String>? sourceId,
    Expression<String>? title,
    Expression<String>? novelUrl,
    Expression<String>? coverUrl,
    Expression<String>? lastReadChapterUrl,
    Expression<double>? lastReadChapterIndex,
    Expression<double>? lastReadScrollOffset,
    Expression<int>? totalChapters,
    Expression<DateTime>? savedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (title != null) 'title': title,
      if (novelUrl != null) 'novel_url': novelUrl,
      if (coverUrl != null) 'cover_url': coverUrl,
      if (lastReadChapterUrl != null)
        'last_read_chapter_url': lastReadChapterUrl,
      if (lastReadChapterIndex != null)
        'last_read_chapter_index': lastReadChapterIndex,
      if (lastReadScrollOffset != null)
        'last_read_scroll_offset': lastReadScrollOffset,
      if (totalChapters != null) 'total_chapters': totalChapters,
      if (savedAt != null) 'saved_at': savedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedNovelsCompanion copyWith(
      {Value<String>? id,
      Value<String>? sourceId,
      Value<String>? title,
      Value<String>? novelUrl,
      Value<String?>? coverUrl,
      Value<String?>? lastReadChapterUrl,
      Value<double?>? lastReadChapterIndex,
      Value<double>? lastReadScrollOffset,
      Value<int>? totalChapters,
      Value<DateTime>? savedAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return SavedNovelsCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      title: title ?? this.title,
      novelUrl: novelUrl ?? this.novelUrl,
      coverUrl: coverUrl ?? this.coverUrl,
      lastReadChapterUrl: lastReadChapterUrl ?? this.lastReadChapterUrl,
      lastReadChapterIndex: lastReadChapterIndex ?? this.lastReadChapterIndex,
      lastReadScrollOffset: lastReadScrollOffset ?? this.lastReadScrollOffset,
      totalChapters: totalChapters ?? this.totalChapters,
      savedAt: savedAt ?? this.savedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (novelUrl.present) {
      map['novel_url'] = Variable<String>(novelUrl.value);
    }
    if (coverUrl.present) {
      map['cover_url'] = Variable<String>(coverUrl.value);
    }
    if (lastReadChapterUrl.present) {
      map['last_read_chapter_url'] = Variable<String>(lastReadChapterUrl.value);
    }
    if (lastReadChapterIndex.present) {
      map['last_read_chapter_index'] =
          Variable<double>(lastReadChapterIndex.value);
    }
    if (lastReadScrollOffset.present) {
      map['last_read_scroll_offset'] =
          Variable<double>(lastReadScrollOffset.value);
    }
    if (totalChapters.present) {
      map['total_chapters'] = Variable<int>(totalChapters.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedNovelsCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('title: $title, ')
          ..write('novelUrl: $novelUrl, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('lastReadChapterUrl: $lastReadChapterUrl, ')
          ..write('lastReadChapterIndex: $lastReadChapterIndex, ')
          ..write('lastReadScrollOffset: $lastReadScrollOffset, ')
          ..write('totalChapters: $totalChapters, ')
          ..write('savedAt: $savedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DownloadedChaptersTable extends DownloadedChapters
    with TableInfo<$DownloadedChaptersTable, DownloadedChapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadedChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _chapterUrlMeta =
      const VerificationMeta('chapterUrl');
  @override
  late final GeneratedColumn<String> chapterUrl = GeneratedColumn<String>(
      'chapter_url', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _novelUrlMeta =
      const VerificationMeta('novelUrl');
  @override
  late final GeneratedColumn<String> novelUrl = GeneratedColumn<String>(
      'novel_url', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceIdMeta =
      const VerificationMeta('sourceId');
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
      'source_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _chapterTitleMeta =
      const VerificationMeta('chapterTitle');
  @override
  late final GeneratedColumn<String> chapterTitle = GeneratedColumn<String>(
      'chapter_title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _chapterNumberMeta =
      const VerificationMeta('chapterNumber');
  @override
  late final GeneratedColumn<double> chapterNumber = GeneratedColumn<double>(
      'chapter_number', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _encryptedPayloadMeta =
      const VerificationMeta('encryptedPayload');
  @override
  late final GeneratedColumn<Uint8List> encryptedPayload =
      GeneratedColumn<Uint8List>('encrypted_payload', aliasedName, false,
          type: DriftSqlType.blob, requiredDuringInsert: true);
  static const VerificationMeta _nonceMeta = const VerificationMeta('nonce');
  @override
  late final GeneratedColumn<Uint8List> nonce = GeneratedColumn<Uint8List>(
      'nonce', aliasedName, false,
      type: DriftSqlType.blob, requiredDuringInsert: true);
  static const VerificationMeta _authTagMeta =
      const VerificationMeta('authTag');
  @override
  late final GeneratedColumn<Uint8List> authTag = GeneratedColumn<Uint8List>(
      'auth_tag', aliasedName, false,
      type: DriftSqlType.blob, requiredDuringInsert: true);
  static const VerificationMeta _prevChapterUrlMeta =
      const VerificationMeta('prevChapterUrl');
  @override
  late final GeneratedColumn<String> prevChapterUrl = GeneratedColumn<String>(
      'prev_chapter_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _nextChapterUrlMeta =
      const VerificationMeta('nextChapterUrl');
  @override
  late final GeneratedColumn<String> nextChapterUrl = GeneratedColumn<String>(
      'next_chapter_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _downloadedAtMeta =
      const VerificationMeta('downloadedAt');
  @override
  late final GeneratedColumn<DateTime> downloadedAt = GeneratedColumn<DateTime>(
      'downloaded_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        chapterUrl,
        novelUrl,
        sourceId,
        chapterTitle,
        chapterNumber,
        encryptedPayload,
        nonce,
        authTag,
        prevChapterUrl,
        nextChapterUrl,
        downloadedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'downloaded_chapters';
  @override
  VerificationContext validateIntegrity(Insertable<DownloadedChapter> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chapter_url')) {
      context.handle(
          _chapterUrlMeta,
          chapterUrl.isAcceptableOrUnknown(
              data['chapter_url']!, _chapterUrlMeta));
    } else if (isInserting) {
      context.missing(_chapterUrlMeta);
    }
    if (data.containsKey('novel_url')) {
      context.handle(_novelUrlMeta,
          novelUrl.isAcceptableOrUnknown(data['novel_url']!, _novelUrlMeta));
    } else if (isInserting) {
      context.missing(_novelUrlMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(_sourceIdMeta,
          sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta));
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('chapter_title')) {
      context.handle(
          _chapterTitleMeta,
          chapterTitle.isAcceptableOrUnknown(
              data['chapter_title']!, _chapterTitleMeta));
    } else if (isInserting) {
      context.missing(_chapterTitleMeta);
    }
    if (data.containsKey('chapter_number')) {
      context.handle(
          _chapterNumberMeta,
          chapterNumber.isAcceptableOrUnknown(
              data['chapter_number']!, _chapterNumberMeta));
    } else if (isInserting) {
      context.missing(_chapterNumberMeta);
    }
    if (data.containsKey('encrypted_payload')) {
      context.handle(
          _encryptedPayloadMeta,
          encryptedPayload.isAcceptableOrUnknown(
              data['encrypted_payload']!, _encryptedPayloadMeta));
    } else if (isInserting) {
      context.missing(_encryptedPayloadMeta);
    }
    if (data.containsKey('nonce')) {
      context.handle(
          _nonceMeta, nonce.isAcceptableOrUnknown(data['nonce']!, _nonceMeta));
    } else if (isInserting) {
      context.missing(_nonceMeta);
    }
    if (data.containsKey('auth_tag')) {
      context.handle(_authTagMeta,
          authTag.isAcceptableOrUnknown(data['auth_tag']!, _authTagMeta));
    } else if (isInserting) {
      context.missing(_authTagMeta);
    }
    if (data.containsKey('prev_chapter_url')) {
      context.handle(
          _prevChapterUrlMeta,
          prevChapterUrl.isAcceptableOrUnknown(
              data['prev_chapter_url']!, _prevChapterUrlMeta));
    }
    if (data.containsKey('next_chapter_url')) {
      context.handle(
          _nextChapterUrlMeta,
          nextChapterUrl.isAcceptableOrUnknown(
              data['next_chapter_url']!, _nextChapterUrlMeta));
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
          _downloadedAtMeta,
          downloadedAt.isAcceptableOrUnknown(
              data['downloaded_at']!, _downloadedAtMeta));
    } else if (isInserting) {
      context.missing(_downloadedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chapterUrl};
  @override
  DownloadedChapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadedChapter(
      chapterUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chapter_url'])!,
      novelUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}novel_url'])!,
      sourceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_id'])!,
      chapterTitle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chapter_title'])!,
      chapterNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}chapter_number'])!,
      encryptedPayload: attachedDatabase.typeMapping.read(
          DriftSqlType.blob, data['${effectivePrefix}encrypted_payload'])!,
      nonce: attachedDatabase.typeMapping
          .read(DriftSqlType.blob, data['${effectivePrefix}nonce'])!,
      authTag: attachedDatabase.typeMapping
          .read(DriftSqlType.blob, data['${effectivePrefix}auth_tag'])!,
      prevChapterUrl: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}prev_chapter_url']),
      nextChapterUrl: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}next_chapter_url']),
      downloadedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}downloaded_at'])!,
    );
  }

  @override
  $DownloadedChaptersTable createAlias(String alias) {
    return $DownloadedChaptersTable(attachedDatabase, alias);
  }
}

class DownloadedChapter extends DataClass
    implements Insertable<DownloadedChapter> {
  final String chapterUrl;
  final String novelUrl;
  final String sourceId;
  final String chapterTitle;
  final double chapterNumber;
  final Uint8List encryptedPayload;
  final Uint8List nonce;
  final Uint8List authTag;
  final String? prevChapterUrl;
  final String? nextChapterUrl;
  final DateTime downloadedAt;
  const DownloadedChapter(
      {required this.chapterUrl,
      required this.novelUrl,
      required this.sourceId,
      required this.chapterTitle,
      required this.chapterNumber,
      required this.encryptedPayload,
      required this.nonce,
      required this.authTag,
      this.prevChapterUrl,
      this.nextChapterUrl,
      required this.downloadedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chapter_url'] = Variable<String>(chapterUrl);
    map['novel_url'] = Variable<String>(novelUrl);
    map['source_id'] = Variable<String>(sourceId);
    map['chapter_title'] = Variable<String>(chapterTitle);
    map['chapter_number'] = Variable<double>(chapterNumber);
    map['encrypted_payload'] = Variable<Uint8List>(encryptedPayload);
    map['nonce'] = Variable<Uint8List>(nonce);
    map['auth_tag'] = Variable<Uint8List>(authTag);
    if (!nullToAbsent || prevChapterUrl != null) {
      map['prev_chapter_url'] = Variable<String>(prevChapterUrl);
    }
    if (!nullToAbsent || nextChapterUrl != null) {
      map['next_chapter_url'] = Variable<String>(nextChapterUrl);
    }
    map['downloaded_at'] = Variable<DateTime>(downloadedAt);
    return map;
  }

  DownloadedChaptersCompanion toCompanion(bool nullToAbsent) {
    return DownloadedChaptersCompanion(
      chapterUrl: Value(chapterUrl),
      novelUrl: Value(novelUrl),
      sourceId: Value(sourceId),
      chapterTitle: Value(chapterTitle),
      chapterNumber: Value(chapterNumber),
      encryptedPayload: Value(encryptedPayload),
      nonce: Value(nonce),
      authTag: Value(authTag),
      prevChapterUrl: prevChapterUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(prevChapterUrl),
      nextChapterUrl: nextChapterUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(nextChapterUrl),
      downloadedAt: Value(downloadedAt),
    );
  }

  factory DownloadedChapter.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadedChapter(
      chapterUrl: serializer.fromJson<String>(json['chapterUrl']),
      novelUrl: serializer.fromJson<String>(json['novelUrl']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      chapterTitle: serializer.fromJson<String>(json['chapterTitle']),
      chapterNumber: serializer.fromJson<double>(json['chapterNumber']),
      encryptedPayload:
          serializer.fromJson<Uint8List>(json['encryptedPayload']),
      nonce: serializer.fromJson<Uint8List>(json['nonce']),
      authTag: serializer.fromJson<Uint8List>(json['authTag']),
      prevChapterUrl: serializer.fromJson<String?>(json['prevChapterUrl']),
      nextChapterUrl: serializer.fromJson<String?>(json['nextChapterUrl']),
      downloadedAt: serializer.fromJson<DateTime>(json['downloadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chapterUrl': serializer.toJson<String>(chapterUrl),
      'novelUrl': serializer.toJson<String>(novelUrl),
      'sourceId': serializer.toJson<String>(sourceId),
      'chapterTitle': serializer.toJson<String>(chapterTitle),
      'chapterNumber': serializer.toJson<double>(chapterNumber),
      'encryptedPayload': serializer.toJson<Uint8List>(encryptedPayload),
      'nonce': serializer.toJson<Uint8List>(nonce),
      'authTag': serializer.toJson<Uint8List>(authTag),
      'prevChapterUrl': serializer.toJson<String?>(prevChapterUrl),
      'nextChapterUrl': serializer.toJson<String?>(nextChapterUrl),
      'downloadedAt': serializer.toJson<DateTime>(downloadedAt),
    };
  }

  DownloadedChapter copyWith(
          {String? chapterUrl,
          String? novelUrl,
          String? sourceId,
          String? chapterTitle,
          double? chapterNumber,
          Uint8List? encryptedPayload,
          Uint8List? nonce,
          Uint8List? authTag,
          Value<String?> prevChapterUrl = const Value.absent(),
          Value<String?> nextChapterUrl = const Value.absent(),
          DateTime? downloadedAt}) =>
      DownloadedChapter(
        chapterUrl: chapterUrl ?? this.chapterUrl,
        novelUrl: novelUrl ?? this.novelUrl,
        sourceId: sourceId ?? this.sourceId,
        chapterTitle: chapterTitle ?? this.chapterTitle,
        chapterNumber: chapterNumber ?? this.chapterNumber,
        encryptedPayload: encryptedPayload ?? this.encryptedPayload,
        nonce: nonce ?? this.nonce,
        authTag: authTag ?? this.authTag,
        prevChapterUrl:
            prevChapterUrl.present ? prevChapterUrl.value : this.prevChapterUrl,
        nextChapterUrl:
            nextChapterUrl.present ? nextChapterUrl.value : this.nextChapterUrl,
        downloadedAt: downloadedAt ?? this.downloadedAt,
      );
  DownloadedChapter copyWithCompanion(DownloadedChaptersCompanion data) {
    return DownloadedChapter(
      chapterUrl:
          data.chapterUrl.present ? data.chapterUrl.value : this.chapterUrl,
      novelUrl: data.novelUrl.present ? data.novelUrl.value : this.novelUrl,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      chapterTitle: data.chapterTitle.present
          ? data.chapterTitle.value
          : this.chapterTitle,
      chapterNumber: data.chapterNumber.present
          ? data.chapterNumber.value
          : this.chapterNumber,
      encryptedPayload: data.encryptedPayload.present
          ? data.encryptedPayload.value
          : this.encryptedPayload,
      nonce: data.nonce.present ? data.nonce.value : this.nonce,
      authTag: data.authTag.present ? data.authTag.value : this.authTag,
      prevChapterUrl: data.prevChapterUrl.present
          ? data.prevChapterUrl.value
          : this.prevChapterUrl,
      nextChapterUrl: data.nextChapterUrl.present
          ? data.nextChapterUrl.value
          : this.nextChapterUrl,
      downloadedAt: data.downloadedAt.present
          ? data.downloadedAt.value
          : this.downloadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadedChapter(')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('novelUrl: $novelUrl, ')
          ..write('sourceId: $sourceId, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('chapterNumber: $chapterNumber, ')
          ..write('encryptedPayload: $encryptedPayload, ')
          ..write('nonce: $nonce, ')
          ..write('authTag: $authTag, ')
          ..write('prevChapterUrl: $prevChapterUrl, ')
          ..write('nextChapterUrl: $nextChapterUrl, ')
          ..write('downloadedAt: $downloadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      chapterUrl,
      novelUrl,
      sourceId,
      chapterTitle,
      chapterNumber,
      $driftBlobEquality.hash(encryptedPayload),
      $driftBlobEquality.hash(nonce),
      $driftBlobEquality.hash(authTag),
      prevChapterUrl,
      nextChapterUrl,
      downloadedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadedChapter &&
          other.chapterUrl == this.chapterUrl &&
          other.novelUrl == this.novelUrl &&
          other.sourceId == this.sourceId &&
          other.chapterTitle == this.chapterTitle &&
          other.chapterNumber == this.chapterNumber &&
          $driftBlobEquality.equals(
              other.encryptedPayload, this.encryptedPayload) &&
          $driftBlobEquality.equals(other.nonce, this.nonce) &&
          $driftBlobEquality.equals(other.authTag, this.authTag) &&
          other.prevChapterUrl == this.prevChapterUrl &&
          other.nextChapterUrl == this.nextChapterUrl &&
          other.downloadedAt == this.downloadedAt);
}

class DownloadedChaptersCompanion extends UpdateCompanion<DownloadedChapter> {
  final Value<String> chapterUrl;
  final Value<String> novelUrl;
  final Value<String> sourceId;
  final Value<String> chapterTitle;
  final Value<double> chapterNumber;
  final Value<Uint8List> encryptedPayload;
  final Value<Uint8List> nonce;
  final Value<Uint8List> authTag;
  final Value<String?> prevChapterUrl;
  final Value<String?> nextChapterUrl;
  final Value<DateTime> downloadedAt;
  final Value<int> rowid;
  const DownloadedChaptersCompanion({
    this.chapterUrl = const Value.absent(),
    this.novelUrl = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.chapterNumber = const Value.absent(),
    this.encryptedPayload = const Value.absent(),
    this.nonce = const Value.absent(),
    this.authTag = const Value.absent(),
    this.prevChapterUrl = const Value.absent(),
    this.nextChapterUrl = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadedChaptersCompanion.insert({
    required String chapterUrl,
    required String novelUrl,
    required String sourceId,
    required String chapterTitle,
    required double chapterNumber,
    required Uint8List encryptedPayload,
    required Uint8List nonce,
    required Uint8List authTag,
    this.prevChapterUrl = const Value.absent(),
    this.nextChapterUrl = const Value.absent(),
    required DateTime downloadedAt,
    this.rowid = const Value.absent(),
  })  : chapterUrl = Value(chapterUrl),
        novelUrl = Value(novelUrl),
        sourceId = Value(sourceId),
        chapterTitle = Value(chapterTitle),
        chapterNumber = Value(chapterNumber),
        encryptedPayload = Value(encryptedPayload),
        nonce = Value(nonce),
        authTag = Value(authTag),
        downloadedAt = Value(downloadedAt);
  static Insertable<DownloadedChapter> custom({
    Expression<String>? chapterUrl,
    Expression<String>? novelUrl,
    Expression<String>? sourceId,
    Expression<String>? chapterTitle,
    Expression<double>? chapterNumber,
    Expression<Uint8List>? encryptedPayload,
    Expression<Uint8List>? nonce,
    Expression<Uint8List>? authTag,
    Expression<String>? prevChapterUrl,
    Expression<String>? nextChapterUrl,
    Expression<DateTime>? downloadedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chapterUrl != null) 'chapter_url': chapterUrl,
      if (novelUrl != null) 'novel_url': novelUrl,
      if (sourceId != null) 'source_id': sourceId,
      if (chapterTitle != null) 'chapter_title': chapterTitle,
      if (chapterNumber != null) 'chapter_number': chapterNumber,
      if (encryptedPayload != null) 'encrypted_payload': encryptedPayload,
      if (nonce != null) 'nonce': nonce,
      if (authTag != null) 'auth_tag': authTag,
      if (prevChapterUrl != null) 'prev_chapter_url': prevChapterUrl,
      if (nextChapterUrl != null) 'next_chapter_url': nextChapterUrl,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadedChaptersCompanion copyWith(
      {Value<String>? chapterUrl,
      Value<String>? novelUrl,
      Value<String>? sourceId,
      Value<String>? chapterTitle,
      Value<double>? chapterNumber,
      Value<Uint8List>? encryptedPayload,
      Value<Uint8List>? nonce,
      Value<Uint8List>? authTag,
      Value<String?>? prevChapterUrl,
      Value<String?>? nextChapterUrl,
      Value<DateTime>? downloadedAt,
      Value<int>? rowid}) {
    return DownloadedChaptersCompanion(
      chapterUrl: chapterUrl ?? this.chapterUrl,
      novelUrl: novelUrl ?? this.novelUrl,
      sourceId: sourceId ?? this.sourceId,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      chapterNumber: chapterNumber ?? this.chapterNumber,
      encryptedPayload: encryptedPayload ?? this.encryptedPayload,
      nonce: nonce ?? this.nonce,
      authTag: authTag ?? this.authTag,
      prevChapterUrl: prevChapterUrl ?? this.prevChapterUrl,
      nextChapterUrl: nextChapterUrl ?? this.nextChapterUrl,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chapterUrl.present) {
      map['chapter_url'] = Variable<String>(chapterUrl.value);
    }
    if (novelUrl.present) {
      map['novel_url'] = Variable<String>(novelUrl.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (chapterTitle.present) {
      map['chapter_title'] = Variable<String>(chapterTitle.value);
    }
    if (chapterNumber.present) {
      map['chapter_number'] = Variable<double>(chapterNumber.value);
    }
    if (encryptedPayload.present) {
      map['encrypted_payload'] = Variable<Uint8List>(encryptedPayload.value);
    }
    if (nonce.present) {
      map['nonce'] = Variable<Uint8List>(nonce.value);
    }
    if (authTag.present) {
      map['auth_tag'] = Variable<Uint8List>(authTag.value);
    }
    if (prevChapterUrl.present) {
      map['prev_chapter_url'] = Variable<String>(prevChapterUrl.value);
    }
    if (nextChapterUrl.present) {
      map['next_chapter_url'] = Variable<String>(nextChapterUrl.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadedChaptersCompanion(')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('novelUrl: $novelUrl, ')
          ..write('sourceId: $sourceId, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('chapterNumber: $chapterNumber, ')
          ..write('encryptedPayload: $encryptedPayload, ')
          ..write('nonce: $nonce, ')
          ..write('authTag: $authTag, ')
          ..write('prevChapterUrl: $prevChapterUrl, ')
          ..write('nextChapterUrl: $nextChapterUrl, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingProgressTable extends ReadingProgress
    with TableInfo<$ReadingProgressTable, ReadingProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta =
      const VerificationMeta('sourceId');
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
      'source_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _novelUrlMeta =
      const VerificationMeta('novelUrl');
  @override
  late final GeneratedColumn<String> novelUrl = GeneratedColumn<String>(
      'novel_url', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _novelTitleMeta =
      const VerificationMeta('novelTitle');
  @override
  late final GeneratedColumn<String> novelTitle = GeneratedColumn<String>(
      'novel_title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _coverUrlMeta =
      const VerificationMeta('coverUrl');
  @override
  late final GeneratedColumn<String> coverUrl = GeneratedColumn<String>(
      'cover_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _chapterUrlMeta =
      const VerificationMeta('chapterUrl');
  @override
  late final GeneratedColumn<String> chapterUrl = GeneratedColumn<String>(
      'chapter_url', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _chapterTitleMeta =
      const VerificationMeta('chapterTitle');
  @override
  late final GeneratedColumn<String> chapterTitle = GeneratedColumn<String>(
      'chapter_title', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _chapterNumberMeta =
      const VerificationMeta('chapterNumber');
  @override
  late final GeneratedColumn<double> chapterNumber = GeneratedColumn<double>(
      'chapter_number', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _paragraphIndexMeta =
      const VerificationMeta('paragraphIndex');
  @override
  late final GeneratedColumn<int> paragraphIndex = GeneratedColumn<int>(
      'paragraph_index', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _paragraphOffsetMeta =
      const VerificationMeta('paragraphOffset');
  @override
  late final GeneratedColumn<int> paragraphOffset = GeneratedColumn<int>(
      'paragraph_offset', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _scrollOffsetMeta =
      const VerificationMeta('scrollOffset');
  @override
  late final GeneratedColumn<double> scrollOffset = GeneratedColumn<double>(
      'scroll_offset', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _lastReadAtMeta =
      const VerificationMeta('lastReadAt');
  @override
  late final GeneratedColumn<DateTime> lastReadAt = GeneratedColumn<DateTime>(
      'last_read_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        sourceId,
        novelUrl,
        novelTitle,
        coverUrl,
        chapterUrl,
        chapterTitle,
        chapterNumber,
        paragraphIndex,
        paragraphOffset,
        scrollOffset,
        lastReadAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_progress';
  @override
  VerificationContext validateIntegrity(
      Insertable<ReadingProgressData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(_sourceIdMeta,
          sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta));
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('novel_url')) {
      context.handle(_novelUrlMeta,
          novelUrl.isAcceptableOrUnknown(data['novel_url']!, _novelUrlMeta));
    } else if (isInserting) {
      context.missing(_novelUrlMeta);
    }
    if (data.containsKey('novel_title')) {
      context.handle(
          _novelTitleMeta,
          novelTitle.isAcceptableOrUnknown(
              data['novel_title']!, _novelTitleMeta));
    }
    if (data.containsKey('cover_url')) {
      context.handle(_coverUrlMeta,
          coverUrl.isAcceptableOrUnknown(data['cover_url']!, _coverUrlMeta));
    }
    if (data.containsKey('chapter_url')) {
      context.handle(
          _chapterUrlMeta,
          chapterUrl.isAcceptableOrUnknown(
              data['chapter_url']!, _chapterUrlMeta));
    } else if (isInserting) {
      context.missing(_chapterUrlMeta);
    }
    if (data.containsKey('chapter_title')) {
      context.handle(
          _chapterTitleMeta,
          chapterTitle.isAcceptableOrUnknown(
              data['chapter_title']!, _chapterTitleMeta));
    }
    if (data.containsKey('chapter_number')) {
      context.handle(
          _chapterNumberMeta,
          chapterNumber.isAcceptableOrUnknown(
              data['chapter_number']!, _chapterNumberMeta));
    }
    if (data.containsKey('paragraph_index')) {
      context.handle(
          _paragraphIndexMeta,
          paragraphIndex.isAcceptableOrUnknown(
              data['paragraph_index']!, _paragraphIndexMeta));
    }
    if (data.containsKey('paragraph_offset')) {
      context.handle(
          _paragraphOffsetMeta,
          paragraphOffset.isAcceptableOrUnknown(
              data['paragraph_offset']!, _paragraphOffsetMeta));
    }
    if (data.containsKey('scroll_offset')) {
      context.handle(
          _scrollOffsetMeta,
          scrollOffset.isAcceptableOrUnknown(
              data['scroll_offset']!, _scrollOffsetMeta));
    }
    if (data.containsKey('last_read_at')) {
      context.handle(
          _lastReadAtMeta,
          lastReadAt.isAcceptableOrUnknown(
              data['last_read_at']!, _lastReadAtMeta));
    } else if (isInserting) {
      context.missing(_lastReadAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId, novelUrl};
  @override
  ReadingProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingProgressData(
      sourceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_id'])!,
      novelUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}novel_url'])!,
      novelTitle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}novel_title'])!,
      coverUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cover_url']),
      chapterUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chapter_url'])!,
      chapterTitle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chapter_title']),
      chapterNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}chapter_number']),
      paragraphIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}paragraph_index'])!,
      paragraphOffset: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}paragraph_offset'])!,
      scrollOffset: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}scroll_offset'])!,
      lastReadAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_read_at'])!,
    );
  }

  @override
  $ReadingProgressTable createAlias(String alias) {
    return $ReadingProgressTable(attachedDatabase, alias);
  }
}

class ReadingProgressData extends DataClass
    implements Insertable<ReadingProgressData> {
  final String sourceId;
  final String novelUrl;
  final String novelTitle;
  final String? coverUrl;
  final String chapterUrl;
  final String? chapterTitle;
  final double? chapterNumber;
  final int paragraphIndex;
  final int paragraphOffset;
  final double scrollOffset;
  final DateTime lastReadAt;
  const ReadingProgressData(
      {required this.sourceId,
      required this.novelUrl,
      required this.novelTitle,
      this.coverUrl,
      required this.chapterUrl,
      this.chapterTitle,
      this.chapterNumber,
      required this.paragraphIndex,
      required this.paragraphOffset,
      required this.scrollOffset,
      required this.lastReadAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['novel_url'] = Variable<String>(novelUrl);
    map['novel_title'] = Variable<String>(novelTitle);
    if (!nullToAbsent || coverUrl != null) {
      map['cover_url'] = Variable<String>(coverUrl);
    }
    map['chapter_url'] = Variable<String>(chapterUrl);
    if (!nullToAbsent || chapterTitle != null) {
      map['chapter_title'] = Variable<String>(chapterTitle);
    }
    if (!nullToAbsent || chapterNumber != null) {
      map['chapter_number'] = Variable<double>(chapterNumber);
    }
    map['paragraph_index'] = Variable<int>(paragraphIndex);
    map['paragraph_offset'] = Variable<int>(paragraphOffset);
    map['scroll_offset'] = Variable<double>(scrollOffset);
    map['last_read_at'] = Variable<DateTime>(lastReadAt);
    return map;
  }

  ReadingProgressCompanion toCompanion(bool nullToAbsent) {
    return ReadingProgressCompanion(
      sourceId: Value(sourceId),
      novelUrl: Value(novelUrl),
      novelTitle: Value(novelTitle),
      coverUrl: coverUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(coverUrl),
      chapterUrl: Value(chapterUrl),
      chapterTitle: chapterTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterTitle),
      chapterNumber: chapterNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterNumber),
      paragraphIndex: Value(paragraphIndex),
      paragraphOffset: Value(paragraphOffset),
      scrollOffset: Value(scrollOffset),
      lastReadAt: Value(lastReadAt),
    );
  }

  factory ReadingProgressData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingProgressData(
      sourceId: serializer.fromJson<String>(json['sourceId']),
      novelUrl: serializer.fromJson<String>(json['novelUrl']),
      novelTitle: serializer.fromJson<String>(json['novelTitle']),
      coverUrl: serializer.fromJson<String?>(json['coverUrl']),
      chapterUrl: serializer.fromJson<String>(json['chapterUrl']),
      chapterTitle: serializer.fromJson<String?>(json['chapterTitle']),
      chapterNumber: serializer.fromJson<double?>(json['chapterNumber']),
      paragraphIndex: serializer.fromJson<int>(json['paragraphIndex']),
      paragraphOffset: serializer.fromJson<int>(json['paragraphOffset']),
      scrollOffset: serializer.fromJson<double>(json['scrollOffset']),
      lastReadAt: serializer.fromJson<DateTime>(json['lastReadAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceId': serializer.toJson<String>(sourceId),
      'novelUrl': serializer.toJson<String>(novelUrl),
      'novelTitle': serializer.toJson<String>(novelTitle),
      'coverUrl': serializer.toJson<String?>(coverUrl),
      'chapterUrl': serializer.toJson<String>(chapterUrl),
      'chapterTitle': serializer.toJson<String?>(chapterTitle),
      'chapterNumber': serializer.toJson<double?>(chapterNumber),
      'paragraphIndex': serializer.toJson<int>(paragraphIndex),
      'paragraphOffset': serializer.toJson<int>(paragraphOffset),
      'scrollOffset': serializer.toJson<double>(scrollOffset),
      'lastReadAt': serializer.toJson<DateTime>(lastReadAt),
    };
  }

  ReadingProgressData copyWith(
          {String? sourceId,
          String? novelUrl,
          String? novelTitle,
          Value<String?> coverUrl = const Value.absent(),
          String? chapterUrl,
          Value<String?> chapterTitle = const Value.absent(),
          Value<double?> chapterNumber = const Value.absent(),
          int? paragraphIndex,
          int? paragraphOffset,
          double? scrollOffset,
          DateTime? lastReadAt}) =>
      ReadingProgressData(
        sourceId: sourceId ?? this.sourceId,
        novelUrl: novelUrl ?? this.novelUrl,
        novelTitle: novelTitle ?? this.novelTitle,
        coverUrl: coverUrl.present ? coverUrl.value : this.coverUrl,
        chapterUrl: chapterUrl ?? this.chapterUrl,
        chapterTitle:
            chapterTitle.present ? chapterTitle.value : this.chapterTitle,
        chapterNumber:
            chapterNumber.present ? chapterNumber.value : this.chapterNumber,
        paragraphIndex: paragraphIndex ?? this.paragraphIndex,
        paragraphOffset: paragraphOffset ?? this.paragraphOffset,
        scrollOffset: scrollOffset ?? this.scrollOffset,
        lastReadAt: lastReadAt ?? this.lastReadAt,
      );
  ReadingProgressData copyWithCompanion(ReadingProgressCompanion data) {
    return ReadingProgressData(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      novelUrl: data.novelUrl.present ? data.novelUrl.value : this.novelUrl,
      novelTitle:
          data.novelTitle.present ? data.novelTitle.value : this.novelTitle,
      coverUrl: data.coverUrl.present ? data.coverUrl.value : this.coverUrl,
      chapterUrl:
          data.chapterUrl.present ? data.chapterUrl.value : this.chapterUrl,
      chapterTitle: data.chapterTitle.present
          ? data.chapterTitle.value
          : this.chapterTitle,
      chapterNumber: data.chapterNumber.present
          ? data.chapterNumber.value
          : this.chapterNumber,
      paragraphIndex: data.paragraphIndex.present
          ? data.paragraphIndex.value
          : this.paragraphIndex,
      paragraphOffset: data.paragraphOffset.present
          ? data.paragraphOffset.value
          : this.paragraphOffset,
      scrollOffset: data.scrollOffset.present
          ? data.scrollOffset.value
          : this.scrollOffset,
      lastReadAt:
          data.lastReadAt.present ? data.lastReadAt.value : this.lastReadAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressData(')
          ..write('sourceId: $sourceId, ')
          ..write('novelUrl: $novelUrl, ')
          ..write('novelTitle: $novelTitle, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('chapterNumber: $chapterNumber, ')
          ..write('paragraphIndex: $paragraphIndex, ')
          ..write('paragraphOffset: $paragraphOffset, ')
          ..write('scrollOffset: $scrollOffset, ')
          ..write('lastReadAt: $lastReadAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      sourceId,
      novelUrl,
      novelTitle,
      coverUrl,
      chapterUrl,
      chapterTitle,
      chapterNumber,
      paragraphIndex,
      paragraphOffset,
      scrollOffset,
      lastReadAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingProgressData &&
          other.sourceId == this.sourceId &&
          other.novelUrl == this.novelUrl &&
          other.novelTitle == this.novelTitle &&
          other.coverUrl == this.coverUrl &&
          other.chapterUrl == this.chapterUrl &&
          other.chapterTitle == this.chapterTitle &&
          other.chapterNumber == this.chapterNumber &&
          other.paragraphIndex == this.paragraphIndex &&
          other.paragraphOffset == this.paragraphOffset &&
          other.scrollOffset == this.scrollOffset &&
          other.lastReadAt == this.lastReadAt);
}

class ReadingProgressCompanion extends UpdateCompanion<ReadingProgressData> {
  final Value<String> sourceId;
  final Value<String> novelUrl;
  final Value<String> novelTitle;
  final Value<String?> coverUrl;
  final Value<String> chapterUrl;
  final Value<String?> chapterTitle;
  final Value<double?> chapterNumber;
  final Value<int> paragraphIndex;
  final Value<int> paragraphOffset;
  final Value<double> scrollOffset;
  final Value<DateTime> lastReadAt;
  final Value<int> rowid;
  const ReadingProgressCompanion({
    this.sourceId = const Value.absent(),
    this.novelUrl = const Value.absent(),
    this.novelTitle = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.chapterUrl = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.chapterNumber = const Value.absent(),
    this.paragraphIndex = const Value.absent(),
    this.paragraphOffset = const Value.absent(),
    this.scrollOffset = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingProgressCompanion.insert({
    required String sourceId,
    required String novelUrl,
    this.novelTitle = const Value.absent(),
    this.coverUrl = const Value.absent(),
    required String chapterUrl,
    this.chapterTitle = const Value.absent(),
    this.chapterNumber = const Value.absent(),
    this.paragraphIndex = const Value.absent(),
    this.paragraphOffset = const Value.absent(),
    this.scrollOffset = const Value.absent(),
    required DateTime lastReadAt,
    this.rowid = const Value.absent(),
  })  : sourceId = Value(sourceId),
        novelUrl = Value(novelUrl),
        chapterUrl = Value(chapterUrl),
        lastReadAt = Value(lastReadAt);
  static Insertable<ReadingProgressData> custom({
    Expression<String>? sourceId,
    Expression<String>? novelUrl,
    Expression<String>? novelTitle,
    Expression<String>? coverUrl,
    Expression<String>? chapterUrl,
    Expression<String>? chapterTitle,
    Expression<double>? chapterNumber,
    Expression<int>? paragraphIndex,
    Expression<int>? paragraphOffset,
    Expression<double>? scrollOffset,
    Expression<DateTime>? lastReadAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (novelUrl != null) 'novel_url': novelUrl,
      if (novelTitle != null) 'novel_title': novelTitle,
      if (coverUrl != null) 'cover_url': coverUrl,
      if (chapterUrl != null) 'chapter_url': chapterUrl,
      if (chapterTitle != null) 'chapter_title': chapterTitle,
      if (chapterNumber != null) 'chapter_number': chapterNumber,
      if (paragraphIndex != null) 'paragraph_index': paragraphIndex,
      if (paragraphOffset != null) 'paragraph_offset': paragraphOffset,
      if (scrollOffset != null) 'scroll_offset': scrollOffset,
      if (lastReadAt != null) 'last_read_at': lastReadAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingProgressCompanion copyWith(
      {Value<String>? sourceId,
      Value<String>? novelUrl,
      Value<String>? novelTitle,
      Value<String?>? coverUrl,
      Value<String>? chapterUrl,
      Value<String?>? chapterTitle,
      Value<double?>? chapterNumber,
      Value<int>? paragraphIndex,
      Value<int>? paragraphOffset,
      Value<double>? scrollOffset,
      Value<DateTime>? lastReadAt,
      Value<int>? rowid}) {
    return ReadingProgressCompanion(
      sourceId: sourceId ?? this.sourceId,
      novelUrl: novelUrl ?? this.novelUrl,
      novelTitle: novelTitle ?? this.novelTitle,
      coverUrl: coverUrl ?? this.coverUrl,
      chapterUrl: chapterUrl ?? this.chapterUrl,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      chapterNumber: chapterNumber ?? this.chapterNumber,
      paragraphIndex: paragraphIndex ?? this.paragraphIndex,
      paragraphOffset: paragraphOffset ?? this.paragraphOffset,
      scrollOffset: scrollOffset ?? this.scrollOffset,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (novelUrl.present) {
      map['novel_url'] = Variable<String>(novelUrl.value);
    }
    if (novelTitle.present) {
      map['novel_title'] = Variable<String>(novelTitle.value);
    }
    if (coverUrl.present) {
      map['cover_url'] = Variable<String>(coverUrl.value);
    }
    if (chapterUrl.present) {
      map['chapter_url'] = Variable<String>(chapterUrl.value);
    }
    if (chapterTitle.present) {
      map['chapter_title'] = Variable<String>(chapterTitle.value);
    }
    if (chapterNumber.present) {
      map['chapter_number'] = Variable<double>(chapterNumber.value);
    }
    if (paragraphIndex.present) {
      map['paragraph_index'] = Variable<int>(paragraphIndex.value);
    }
    if (paragraphOffset.present) {
      map['paragraph_offset'] = Variable<int>(paragraphOffset.value);
    }
    if (scrollOffset.present) {
      map['scroll_offset'] = Variable<double>(scrollOffset.value);
    }
    if (lastReadAt.present) {
      map['last_read_at'] = Variable<DateTime>(lastReadAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('novelUrl: $novelUrl, ')
          ..write('novelTitle: $novelTitle, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('chapterNumber: $chapterNumber, ')
          ..write('paragraphIndex: $paragraphIndex, ')
          ..write('paragraphOffset: $paragraphOffset, ')
          ..write('scrollOffset: $scrollOffset, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SavedNovelsTable savedNovels = $SavedNovelsTable(this);
  late final $DownloadedChaptersTable downloadedChapters =
      $DownloadedChaptersTable(this);
  late final $ReadingProgressTable readingProgress =
      $ReadingProgressTable(this);
  late final Index downloadedChaptersNovelUrlIdx = Index(
      'downloaded_chapters_novel_url_idx',
      'CREATE INDEX downloaded_chapters_novel_url_idx ON downloaded_chapters (novel_url)');
  late final Index readingProgressLastReadAtIdx = Index(
      'reading_progress_last_read_at_idx',
      'CREATE INDEX reading_progress_last_read_at_idx ON reading_progress (last_read_at)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        savedNovels,
        downloadedChapters,
        readingProgress,
        downloadedChaptersNovelUrlIdx,
        readingProgressLastReadAtIdx
      ];
}

typedef $$SavedNovelsTableCreateCompanionBuilder = SavedNovelsCompanion
    Function({
  required String id,
  required String sourceId,
  required String title,
  required String novelUrl,
  Value<String?> coverUrl,
  Value<String?> lastReadChapterUrl,
  Value<double?> lastReadChapterIndex,
  Value<double> lastReadScrollOffset,
  Value<int> totalChapters,
  required DateTime savedAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$SavedNovelsTableUpdateCompanionBuilder = SavedNovelsCompanion
    Function({
  Value<String> id,
  Value<String> sourceId,
  Value<String> title,
  Value<String> novelUrl,
  Value<String?> coverUrl,
  Value<String?> lastReadChapterUrl,
  Value<double?> lastReadChapterIndex,
  Value<double> lastReadScrollOffset,
  Value<int> totalChapters,
  Value<DateTime> savedAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SavedNovelsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedNovelsTable> {
  $$SavedNovelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get novelUrl => $composableBuilder(
      column: $table.novelUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get coverUrl => $composableBuilder(
      column: $table.coverUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastReadChapterUrl => $composableBuilder(
      column: $table.lastReadChapterUrl,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lastReadChapterIndex => $composableBuilder(
      column: $table.lastReadChapterIndex,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lastReadScrollOffset => $composableBuilder(
      column: $table.lastReadScrollOffset,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalChapters => $composableBuilder(
      column: $table.totalChapters, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
      column: $table.savedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SavedNovelsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedNovelsTable> {
  $$SavedNovelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get novelUrl => $composableBuilder(
      column: $table.novelUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get coverUrl => $composableBuilder(
      column: $table.coverUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastReadChapterUrl => $composableBuilder(
      column: $table.lastReadChapterUrl,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lastReadChapterIndex => $composableBuilder(
      column: $table.lastReadChapterIndex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lastReadScrollOffset => $composableBuilder(
      column: $table.lastReadScrollOffset,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalChapters => $composableBuilder(
      column: $table.totalChapters,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
      column: $table.savedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SavedNovelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedNovelsTable> {
  $$SavedNovelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get novelUrl =>
      $composableBuilder(column: $table.novelUrl, builder: (column) => column);

  GeneratedColumn<String> get coverUrl =>
      $composableBuilder(column: $table.coverUrl, builder: (column) => column);

  GeneratedColumn<String> get lastReadChapterUrl => $composableBuilder(
      column: $table.lastReadChapterUrl, builder: (column) => column);

  GeneratedColumn<double> get lastReadChapterIndex => $composableBuilder(
      column: $table.lastReadChapterIndex, builder: (column) => column);

  GeneratedColumn<double> get lastReadScrollOffset => $composableBuilder(
      column: $table.lastReadScrollOffset, builder: (column) => column);

  GeneratedColumn<int> get totalChapters => $composableBuilder(
      column: $table.totalChapters, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SavedNovelsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SavedNovelsTable,
    SavedNovel,
    $$SavedNovelsTableFilterComposer,
    $$SavedNovelsTableOrderingComposer,
    $$SavedNovelsTableAnnotationComposer,
    $$SavedNovelsTableCreateCompanionBuilder,
    $$SavedNovelsTableUpdateCompanionBuilder,
    (SavedNovel, BaseReferences<_$AppDatabase, $SavedNovelsTable, SavedNovel>),
    SavedNovel,
    PrefetchHooks Function()> {
  $$SavedNovelsTableTableManager(_$AppDatabase db, $SavedNovelsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedNovelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedNovelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedNovelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> sourceId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> novelUrl = const Value.absent(),
            Value<String?> coverUrl = const Value.absent(),
            Value<String?> lastReadChapterUrl = const Value.absent(),
            Value<double?> lastReadChapterIndex = const Value.absent(),
            Value<double> lastReadScrollOffset = const Value.absent(),
            Value<int> totalChapters = const Value.absent(),
            Value<DateTime> savedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SavedNovelsCompanion(
            id: id,
            sourceId: sourceId,
            title: title,
            novelUrl: novelUrl,
            coverUrl: coverUrl,
            lastReadChapterUrl: lastReadChapterUrl,
            lastReadChapterIndex: lastReadChapterIndex,
            lastReadScrollOffset: lastReadScrollOffset,
            totalChapters: totalChapters,
            savedAt: savedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String sourceId,
            required String title,
            required String novelUrl,
            Value<String?> coverUrl = const Value.absent(),
            Value<String?> lastReadChapterUrl = const Value.absent(),
            Value<double?> lastReadChapterIndex = const Value.absent(),
            Value<double> lastReadScrollOffset = const Value.absent(),
            Value<int> totalChapters = const Value.absent(),
            required DateTime savedAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SavedNovelsCompanion.insert(
            id: id,
            sourceId: sourceId,
            title: title,
            novelUrl: novelUrl,
            coverUrl: coverUrl,
            lastReadChapterUrl: lastReadChapterUrl,
            lastReadChapterIndex: lastReadChapterIndex,
            lastReadScrollOffset: lastReadScrollOffset,
            totalChapters: totalChapters,
            savedAt: savedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SavedNovelsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SavedNovelsTable,
    SavedNovel,
    $$SavedNovelsTableFilterComposer,
    $$SavedNovelsTableOrderingComposer,
    $$SavedNovelsTableAnnotationComposer,
    $$SavedNovelsTableCreateCompanionBuilder,
    $$SavedNovelsTableUpdateCompanionBuilder,
    (SavedNovel, BaseReferences<_$AppDatabase, $SavedNovelsTable, SavedNovel>),
    SavedNovel,
    PrefetchHooks Function()>;
typedef $$DownloadedChaptersTableCreateCompanionBuilder
    = DownloadedChaptersCompanion Function({
  required String chapterUrl,
  required String novelUrl,
  required String sourceId,
  required String chapterTitle,
  required double chapterNumber,
  required Uint8List encryptedPayload,
  required Uint8List nonce,
  required Uint8List authTag,
  Value<String?> prevChapterUrl,
  Value<String?> nextChapterUrl,
  required DateTime downloadedAt,
  Value<int> rowid,
});
typedef $$DownloadedChaptersTableUpdateCompanionBuilder
    = DownloadedChaptersCompanion Function({
  Value<String> chapterUrl,
  Value<String> novelUrl,
  Value<String> sourceId,
  Value<String> chapterTitle,
  Value<double> chapterNumber,
  Value<Uint8List> encryptedPayload,
  Value<Uint8List> nonce,
  Value<Uint8List> authTag,
  Value<String?> prevChapterUrl,
  Value<String?> nextChapterUrl,
  Value<DateTime> downloadedAt,
  Value<int> rowid,
});

class $$DownloadedChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadedChaptersTable> {
  $$DownloadedChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chapterUrl => $composableBuilder(
      column: $table.chapterUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get novelUrl => $composableBuilder(
      column: $table.novelUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chapterTitle => $composableBuilder(
      column: $table.chapterTitle, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get chapterNumber => $composableBuilder(
      column: $table.chapterNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get encryptedPayload => $composableBuilder(
      column: $table.encryptedPayload,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get nonce => $composableBuilder(
      column: $table.nonce, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get authTag => $composableBuilder(
      column: $table.authTag, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get prevChapterUrl => $composableBuilder(
      column: $table.prevChapterUrl,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nextChapterUrl => $composableBuilder(
      column: $table.nextChapterUrl,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get downloadedAt => $composableBuilder(
      column: $table.downloadedAt, builder: (column) => ColumnFilters(column));
}

class $$DownloadedChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadedChaptersTable> {
  $$DownloadedChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chapterUrl => $composableBuilder(
      column: $table.chapterUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get novelUrl => $composableBuilder(
      column: $table.novelUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chapterTitle => $composableBuilder(
      column: $table.chapterTitle,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get chapterNumber => $composableBuilder(
      column: $table.chapterNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get encryptedPayload => $composableBuilder(
      column: $table.encryptedPayload,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get nonce => $composableBuilder(
      column: $table.nonce, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get authTag => $composableBuilder(
      column: $table.authTag, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get prevChapterUrl => $composableBuilder(
      column: $table.prevChapterUrl,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nextChapterUrl => $composableBuilder(
      column: $table.nextChapterUrl,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get downloadedAt => $composableBuilder(
      column: $table.downloadedAt,
      builder: (column) => ColumnOrderings(column));
}

class $$DownloadedChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadedChaptersTable> {
  $$DownloadedChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chapterUrl => $composableBuilder(
      column: $table.chapterUrl, builder: (column) => column);

  GeneratedColumn<String> get novelUrl =>
      $composableBuilder(column: $table.novelUrl, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get chapterTitle => $composableBuilder(
      column: $table.chapterTitle, builder: (column) => column);

  GeneratedColumn<double> get chapterNumber => $composableBuilder(
      column: $table.chapterNumber, builder: (column) => column);

  GeneratedColumn<Uint8List> get encryptedPayload => $composableBuilder(
      column: $table.encryptedPayload, builder: (column) => column);

  GeneratedColumn<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => column);

  GeneratedColumn<Uint8List> get authTag =>
      $composableBuilder(column: $table.authTag, builder: (column) => column);

  GeneratedColumn<String> get prevChapterUrl => $composableBuilder(
      column: $table.prevChapterUrl, builder: (column) => column);

  GeneratedColumn<String> get nextChapterUrl => $composableBuilder(
      column: $table.nextChapterUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get downloadedAt => $composableBuilder(
      column: $table.downloadedAt, builder: (column) => column);
}

class $$DownloadedChaptersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DownloadedChaptersTable,
    DownloadedChapter,
    $$DownloadedChaptersTableFilterComposer,
    $$DownloadedChaptersTableOrderingComposer,
    $$DownloadedChaptersTableAnnotationComposer,
    $$DownloadedChaptersTableCreateCompanionBuilder,
    $$DownloadedChaptersTableUpdateCompanionBuilder,
    (
      DownloadedChapter,
      BaseReferences<_$AppDatabase, $DownloadedChaptersTable, DownloadedChapter>
    ),
    DownloadedChapter,
    PrefetchHooks Function()> {
  $$DownloadedChaptersTableTableManager(
      _$AppDatabase db, $DownloadedChaptersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadedChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadedChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadedChaptersTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> chapterUrl = const Value.absent(),
            Value<String> novelUrl = const Value.absent(),
            Value<String> sourceId = const Value.absent(),
            Value<String> chapterTitle = const Value.absent(),
            Value<double> chapterNumber = const Value.absent(),
            Value<Uint8List> encryptedPayload = const Value.absent(),
            Value<Uint8List> nonce = const Value.absent(),
            Value<Uint8List> authTag = const Value.absent(),
            Value<String?> prevChapterUrl = const Value.absent(),
            Value<String?> nextChapterUrl = const Value.absent(),
            Value<DateTime> downloadedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DownloadedChaptersCompanion(
            chapterUrl: chapterUrl,
            novelUrl: novelUrl,
            sourceId: sourceId,
            chapterTitle: chapterTitle,
            chapterNumber: chapterNumber,
            encryptedPayload: encryptedPayload,
            nonce: nonce,
            authTag: authTag,
            prevChapterUrl: prevChapterUrl,
            nextChapterUrl: nextChapterUrl,
            downloadedAt: downloadedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String chapterUrl,
            required String novelUrl,
            required String sourceId,
            required String chapterTitle,
            required double chapterNumber,
            required Uint8List encryptedPayload,
            required Uint8List nonce,
            required Uint8List authTag,
            Value<String?> prevChapterUrl = const Value.absent(),
            Value<String?> nextChapterUrl = const Value.absent(),
            required DateTime downloadedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              DownloadedChaptersCompanion.insert(
            chapterUrl: chapterUrl,
            novelUrl: novelUrl,
            sourceId: sourceId,
            chapterTitle: chapterTitle,
            chapterNumber: chapterNumber,
            encryptedPayload: encryptedPayload,
            nonce: nonce,
            authTag: authTag,
            prevChapterUrl: prevChapterUrl,
            nextChapterUrl: nextChapterUrl,
            downloadedAt: downloadedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DownloadedChaptersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DownloadedChaptersTable,
    DownloadedChapter,
    $$DownloadedChaptersTableFilterComposer,
    $$DownloadedChaptersTableOrderingComposer,
    $$DownloadedChaptersTableAnnotationComposer,
    $$DownloadedChaptersTableCreateCompanionBuilder,
    $$DownloadedChaptersTableUpdateCompanionBuilder,
    (
      DownloadedChapter,
      BaseReferences<_$AppDatabase, $DownloadedChaptersTable, DownloadedChapter>
    ),
    DownloadedChapter,
    PrefetchHooks Function()>;
typedef $$ReadingProgressTableCreateCompanionBuilder = ReadingProgressCompanion
    Function({
  required String sourceId,
  required String novelUrl,
  Value<String> novelTitle,
  Value<String?> coverUrl,
  required String chapterUrl,
  Value<String?> chapterTitle,
  Value<double?> chapterNumber,
  Value<int> paragraphIndex,
  Value<int> paragraphOffset,
  Value<double> scrollOffset,
  required DateTime lastReadAt,
  Value<int> rowid,
});
typedef $$ReadingProgressTableUpdateCompanionBuilder = ReadingProgressCompanion
    Function({
  Value<String> sourceId,
  Value<String> novelUrl,
  Value<String> novelTitle,
  Value<String?> coverUrl,
  Value<String> chapterUrl,
  Value<String?> chapterTitle,
  Value<double?> chapterNumber,
  Value<int> paragraphIndex,
  Value<int> paragraphOffset,
  Value<double> scrollOffset,
  Value<DateTime> lastReadAt,
  Value<int> rowid,
});

class $$ReadingProgressTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get novelUrl => $composableBuilder(
      column: $table.novelUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get novelTitle => $composableBuilder(
      column: $table.novelTitle, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get coverUrl => $composableBuilder(
      column: $table.coverUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chapterUrl => $composableBuilder(
      column: $table.chapterUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chapterTitle => $composableBuilder(
      column: $table.chapterTitle, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get chapterNumber => $composableBuilder(
      column: $table.chapterNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get paragraphIndex => $composableBuilder(
      column: $table.paragraphIndex,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get paragraphOffset => $composableBuilder(
      column: $table.paragraphOffset,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get scrollOffset => $composableBuilder(
      column: $table.scrollOffset, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastReadAt => $composableBuilder(
      column: $table.lastReadAt, builder: (column) => ColumnFilters(column));
}

class $$ReadingProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get novelUrl => $composableBuilder(
      column: $table.novelUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get novelTitle => $composableBuilder(
      column: $table.novelTitle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get coverUrl => $composableBuilder(
      column: $table.coverUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chapterUrl => $composableBuilder(
      column: $table.chapterUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chapterTitle => $composableBuilder(
      column: $table.chapterTitle,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get chapterNumber => $composableBuilder(
      column: $table.chapterNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get paragraphIndex => $composableBuilder(
      column: $table.paragraphIndex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get paragraphOffset => $composableBuilder(
      column: $table.paragraphOffset,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get scrollOffset => $composableBuilder(
      column: $table.scrollOffset,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastReadAt => $composableBuilder(
      column: $table.lastReadAt, builder: (column) => ColumnOrderings(column));
}

class $$ReadingProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get novelUrl =>
      $composableBuilder(column: $table.novelUrl, builder: (column) => column);

  GeneratedColumn<String> get novelTitle => $composableBuilder(
      column: $table.novelTitle, builder: (column) => column);

  GeneratedColumn<String> get coverUrl =>
      $composableBuilder(column: $table.coverUrl, builder: (column) => column);

  GeneratedColumn<String> get chapterUrl => $composableBuilder(
      column: $table.chapterUrl, builder: (column) => column);

  GeneratedColumn<String> get chapterTitle => $composableBuilder(
      column: $table.chapterTitle, builder: (column) => column);

  GeneratedColumn<double> get chapterNumber => $composableBuilder(
      column: $table.chapterNumber, builder: (column) => column);

  GeneratedColumn<int> get paragraphIndex => $composableBuilder(
      column: $table.paragraphIndex, builder: (column) => column);

  GeneratedColumn<int> get paragraphOffset => $composableBuilder(
      column: $table.paragraphOffset, builder: (column) => column);

  GeneratedColumn<double> get scrollOffset => $composableBuilder(
      column: $table.scrollOffset, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReadAt => $composableBuilder(
      column: $table.lastReadAt, builder: (column) => column);
}

class $$ReadingProgressTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ReadingProgressTable,
    ReadingProgressData,
    $$ReadingProgressTableFilterComposer,
    $$ReadingProgressTableOrderingComposer,
    $$ReadingProgressTableAnnotationComposer,
    $$ReadingProgressTableCreateCompanionBuilder,
    $$ReadingProgressTableUpdateCompanionBuilder,
    (
      ReadingProgressData,
      BaseReferences<_$AppDatabase, $ReadingProgressTable, ReadingProgressData>
    ),
    ReadingProgressData,
    PrefetchHooks Function()> {
  $$ReadingProgressTableTableManager(
      _$AppDatabase db, $ReadingProgressTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> sourceId = const Value.absent(),
            Value<String> novelUrl = const Value.absent(),
            Value<String> novelTitle = const Value.absent(),
            Value<String?> coverUrl = const Value.absent(),
            Value<String> chapterUrl = const Value.absent(),
            Value<String?> chapterTitle = const Value.absent(),
            Value<double?> chapterNumber = const Value.absent(),
            Value<int> paragraphIndex = const Value.absent(),
            Value<int> paragraphOffset = const Value.absent(),
            Value<double> scrollOffset = const Value.absent(),
            Value<DateTime> lastReadAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ReadingProgressCompanion(
            sourceId: sourceId,
            novelUrl: novelUrl,
            novelTitle: novelTitle,
            coverUrl: coverUrl,
            chapterUrl: chapterUrl,
            chapterTitle: chapterTitle,
            chapterNumber: chapterNumber,
            paragraphIndex: paragraphIndex,
            paragraphOffset: paragraphOffset,
            scrollOffset: scrollOffset,
            lastReadAt: lastReadAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String sourceId,
            required String novelUrl,
            Value<String> novelTitle = const Value.absent(),
            Value<String?> coverUrl = const Value.absent(),
            required String chapterUrl,
            Value<String?> chapterTitle = const Value.absent(),
            Value<double?> chapterNumber = const Value.absent(),
            Value<int> paragraphIndex = const Value.absent(),
            Value<int> paragraphOffset = const Value.absent(),
            Value<double> scrollOffset = const Value.absent(),
            required DateTime lastReadAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              ReadingProgressCompanion.insert(
            sourceId: sourceId,
            novelUrl: novelUrl,
            novelTitle: novelTitle,
            coverUrl: coverUrl,
            chapterUrl: chapterUrl,
            chapterTitle: chapterTitle,
            chapterNumber: chapterNumber,
            paragraphIndex: paragraphIndex,
            paragraphOffset: paragraphOffset,
            scrollOffset: scrollOffset,
            lastReadAt: lastReadAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ReadingProgressTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ReadingProgressTable,
    ReadingProgressData,
    $$ReadingProgressTableFilterComposer,
    $$ReadingProgressTableOrderingComposer,
    $$ReadingProgressTableAnnotationComposer,
    $$ReadingProgressTableCreateCompanionBuilder,
    $$ReadingProgressTableUpdateCompanionBuilder,
    (
      ReadingProgressData,
      BaseReferences<_$AppDatabase, $ReadingProgressTable, ReadingProgressData>
    ),
    ReadingProgressData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SavedNovelsTableTableManager get savedNovels =>
      $$SavedNovelsTableTableManager(_db, _db.savedNovels);
  $$DownloadedChaptersTableTableManager get downloadedChapters =>
      $$DownloadedChaptersTableTableManager(_db, _db.downloadedChapters);
  $$ReadingProgressTableTableManager get readingProgress =>
      $$ReadingProgressTableTableManager(_db, _db.readingProgress);
}
