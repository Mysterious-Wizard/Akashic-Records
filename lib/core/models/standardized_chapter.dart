import 'package:freezed_annotation/freezed_annotation.dart';

part 'standardized_chapter.freezed.dart';
part 'standardized_chapter.g.dart';

@freezed
class StandardizedChapter with _$StandardizedChapter {
  const factory StandardizedChapter({
    required String title,
    @JsonKey(name: 'chapter_number') double? chapterNumber,
    required List<String> paragraphs,
    @JsonKey(name: 'prev_chapter_url') String? prevChapterUrl,
    @JsonKey(name: 'next_chapter_url') String? nextChapterUrl,
    @JsonKey(name: 'source_id') required String sourceId,
    @JsonKey(name: 'from_cache') @Default(false) bool fromCache,
    @JsonKey(name: 'elapsed_ms') @Default(0.0) double elapsedMs,
  }) = _StandardizedChapter;

  factory StandardizedChapter.fromJson(Map<String, dynamic> json) =>
      _$StandardizedChapterFromJson(json);
}
