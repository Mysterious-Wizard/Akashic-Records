// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingest_payloads.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$IngestChapterRequestImpl _$$IngestChapterRequestImplFromJson(
        Map<String, dynamic> json) =>
    _$IngestChapterRequestImpl(
      sourceId: json['source_id'] as String,
      chapterUrl: json['chapter_url'] as String,
      rawHtml: json['raw_html'] as String,
      novelTitle: json['novel_title'] as String? ?? '',
    );

Map<String, dynamic> _$$IngestChapterRequestImplToJson(
        _$IngestChapterRequestImpl instance) =>
    <String, dynamic>{
      'source_id': instance.sourceId,
      'chapter_url': instance.chapterUrl,
      'raw_html': instance.rawHtml,
      'novel_title': instance.novelTitle,
    };

_$IngestChapterListRequestImpl _$$IngestChapterListRequestImplFromJson(
        Map<String, dynamic> json) =>
    _$IngestChapterListRequestImpl(
      sourceId: json['source_id'] as String,
      novelUrl: json['novel_url'] as String,
      rawHtml: json['raw_html'] as String,
      title: json['title'] as String?,
    );

Map<String, dynamic> _$$IngestChapterListRequestImplToJson(
        _$IngestChapterListRequestImpl instance) =>
    <String, dynamic>{
      'source_id': instance.sourceId,
      'novel_url': instance.novelUrl,
      'raw_html': instance.rawHtml,
      'title': instance.title,
    };

_$IngestSearchRequestImpl _$$IngestSearchRequestImplFromJson(
        Map<String, dynamic> json) =>
    _$IngestSearchRequestImpl(
      sourceId: json['source_id'] as String,
      query: json['query'] as String,
      rawHtml: json['raw_html'] as String,
    );

Map<String, dynamic> _$$IngestSearchRequestImplToJson(
        _$IngestSearchRequestImpl instance) =>
    <String, dynamic>{
      'source_id': instance.sourceId,
      'query': instance.query,
      'raw_html': instance.rawHtml,
    };
