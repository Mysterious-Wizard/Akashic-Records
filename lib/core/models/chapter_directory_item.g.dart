// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chapter_directory_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ChapterDirectoryItemImpl _$$ChapterDirectoryItemImplFromJson(
        Map<String, dynamic> json) =>
    _$ChapterDirectoryItemImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      url: json['url'] as String,
      chapterNumber: (json['chapter_number'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$$ChapterDirectoryItemImplToJson(
        _$ChapterDirectoryItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'url': instance.url,
      'chapter_number': instance.chapterNumber,
    };

_$ChapterListResponseImpl _$$ChapterListResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$ChapterListResponseImpl(
      sourceId: json['source_id'] as String,
      novelUrl: json['novel_url'] as String,
      total: (json['total'] as num).toInt(),
      chapters: (json['chapters'] as List<dynamic>)
          .map((e) => ChapterDirectoryItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      fromCache: json['from_cache'] as bool? ?? false,
      elapsedMs: (json['elapsed_ms'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$ChapterListResponseImplToJson(
        _$ChapterListResponseImpl instance) =>
    <String, dynamic>{
      'source_id': instance.sourceId,
      'novel_url': instance.novelUrl,
      'total': instance.total,
      'chapters': instance.chapters.map((e) => e.toJson()).toList(),
      'from_cache': instance.fromCache,
      'elapsed_ms': instance.elapsedMs,
    };
