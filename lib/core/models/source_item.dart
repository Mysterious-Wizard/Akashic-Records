import 'package:freezed_annotation/freezed_annotation.dart';

part 'source_item.freezed.dart';
part 'source_item.g.dart';

@freezed
class SourceItem with _$SourceItem {
  const factory SourceItem({
    required String id,
    required String name,
    @JsonKey(name: 'base_url') required String baseUrl,
    @Default(true) bool enabled,
  }) = _SourceItem;

  factory SourceItem.fromJson(Map<String, dynamic> json) =>
      _$SourceItemFromJson(json);
}
