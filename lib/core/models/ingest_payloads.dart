import 'package:freezed_annotation/freezed_annotation.dart';

part 'ingest_payloads.freezed.dart';
part 'ingest_payloads.g.dart';

@freezed
class IngestChapterRequest with _$IngestChapterRequest {
  const factory IngestChapterRequest({
    @JsonKey(name: 'source_id') required String sourceId,
    @JsonKey(name: 'chapter_url') required String chapterUrl,
    @JsonKey(name: 'raw_html') required String rawHtml,
    @JsonKey(name: 'novel_title') @Default('') String novelTitle,
  }) = _IngestChapterRequest;

  factory IngestChapterRequest.fromJson(Map<String, dynamic> json) =>
      _$IngestChapterRequestFromJson(json);
}

@freezed
class IngestChapterListRequest with _$IngestChapterListRequest {
  const factory IngestChapterListRequest({
    @JsonKey(name: 'source_id') required String sourceId,
    @JsonKey(name: 'novel_url') required String novelUrl,
    @JsonKey(name: 'raw_html') required String rawHtml,
    String? title,
  }) = _IngestChapterListRequest;

  factory IngestChapterListRequest.fromJson(Map<String, dynamic> json) =>
      _$IngestChapterListRequestFromJson(json);
}

@freezed
class IngestSearchRequest with _$IngestSearchRequest {
  const factory IngestSearchRequest({
    @JsonKey(name: 'source_id') required String sourceId,
    required String query,
    @JsonKey(name: 'raw_html') required String rawHtml,
  }) = _IngestSearchRequest;

  factory IngestSearchRequest.fromJson(Map<String, dynamic> json) =>
      _$IngestSearchRequestFromJson(json);
}
