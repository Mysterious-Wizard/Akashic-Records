import 'package:freezed_annotation/freezed_annotation.dart';

part 'novel_search_result.freezed.dart';
part 'novel_search_result.g.dart';

@freezed
class NovelSearchResult with _$NovelSearchResult {
  const factory NovelSearchResult({
    required String id,
    required String title,
    required String url,
    @JsonKey(name: 'cover_url') String? coverUrl,
    @JsonKey(name: 'source_id') required String sourceId,
    @JsonKey(name: 'latest_chapter') String? latestChapter,
  }) = _NovelSearchResult;

  factory NovelSearchResult.fromJson(Map<String, dynamic> json) =>
      _$NovelSearchResultFromJson(json);
}

@freezed
class SearchResponse with _$SearchResponse {
  const factory SearchResponse({
    required String query,
    required int total,
    required List<NovelSearchResult> results,
    @JsonKey(name: 'from_cache') @Default(false) bool fromCache,
    @JsonKey(name: 'elapsed_ms') @Default(0.0) double elapsedMs,
  }) = _SearchResponse;

  factory SearchResponse.fromJson(Map<String, dynamic> json) =>
      _$SearchResponseFromJson(json);
}
