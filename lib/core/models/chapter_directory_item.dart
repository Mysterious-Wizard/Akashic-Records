import 'package:freezed_annotation/freezed_annotation.dart';

part 'chapter_directory_item.freezed.dart';
part 'chapter_directory_item.g.dart';

@freezed
class ChapterDirectoryItem with _$ChapterDirectoryItem {
  const factory ChapterDirectoryItem({
    required String id,
    required String title,
    required String url,
    @JsonKey(name: 'chapter_number') double? chapterNumber,
  }) = _ChapterDirectoryItem;

  factory ChapterDirectoryItem.fromJson(Map<String, dynamic> json) =>
      _$ChapterDirectoryItemFromJson(json);
}

@freezed
class ChapterListResponse with _$ChapterListResponse {
  const factory ChapterListResponse({
    @JsonKey(name: 'source_id') required String sourceId,
    @JsonKey(name: 'novel_url') required String novelUrl,
    required int total,
    required List<ChapterDirectoryItem> chapters,
    @JsonKey(name: 'from_cache') @Default(false) bool fromCache,
    @JsonKey(name: 'elapsed_ms') @Default(0.0) double elapsedMs,
  }) = _ChapterListResponse;

  factory ChapterListResponse.fromJson(Map<String, dynamic> json) =>
      _$ChapterListResponseFromJson(json);
}
