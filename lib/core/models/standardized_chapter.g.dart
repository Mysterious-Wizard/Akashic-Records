// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'standardized_chapter.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StandardizedChapterImpl _$$StandardizedChapterImplFromJson(
        Map<String, dynamic> json) =>
    _$StandardizedChapterImpl(
      title: json['title'] as String,
      chapterNumber: (json['chapter_number'] as num?)?.toDouble(),
      paragraphs: (json['paragraphs'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      prevChapterUrl: json['prev_chapter_url'] as String?,
      nextChapterUrl: json['next_chapter_url'] as String?,
      sourceId: json['source_id'] as String,
      fromCache: json['from_cache'] as bool? ?? false,
      elapsedMs: (json['elapsed_ms'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$StandardizedChapterImplToJson(
        _$StandardizedChapterImpl instance) =>
    <String, dynamic>{
      'title': instance.title,
      'chapter_number': instance.chapterNumber,
      'paragraphs': instance.paragraphs,
      'prev_chapter_url': instance.prevChapterUrl,
      'next_chapter_url': instance.nextChapterUrl,
      'source_id': instance.sourceId,
      'from_cache': instance.fromCache,
      'elapsed_ms': instance.elapsedMs,
    };
