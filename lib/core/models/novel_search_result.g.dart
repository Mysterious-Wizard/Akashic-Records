// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'novel_search_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$NovelSearchResultImpl _$$NovelSearchResultImplFromJson(
        Map<String, dynamic> json) =>
    _$NovelSearchResultImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      url: json['url'] as String,
      coverUrl: json['cover_url'] as String?,
      sourceId: json['source_id'] as String,
      latestChapter: json['latest_chapter'] as String?,
    );

Map<String, dynamic> _$$NovelSearchResultImplToJson(
        _$NovelSearchResultImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'url': instance.url,
      'cover_url': instance.coverUrl,
      'source_id': instance.sourceId,
      'latest_chapter': instance.latestChapter,
    };

_$SearchResponseImpl _$$SearchResponseImplFromJson(Map<String, dynamic> json) =>
    _$SearchResponseImpl(
      query: json['query'] as String,
      total: (json['total'] as num).toInt(),
      results: (json['results'] as List<dynamic>)
          .map((e) => NovelSearchResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      fromCache: json['from_cache'] as bool? ?? false,
      elapsedMs: (json['elapsed_ms'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$SearchResponseImplToJson(
        _$SearchResponseImpl instance) =>
    <String, dynamic>{
      'query': instance.query,
      'total': instance.total,
      'results': instance.results.map((e) => e.toJson()).toList(),
      'from_cache': instance.fromCache,
      'elapsed_ms': instance.elapsedMs,
    };
