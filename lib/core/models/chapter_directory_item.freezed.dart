// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chapter_directory_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ChapterDirectoryItem _$ChapterDirectoryItemFromJson(Map<String, dynamic> json) {
  return _ChapterDirectoryItem.fromJson(json);
}

/// @nodoc
mixin _$ChapterDirectoryItem {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get url => throw _privateConstructorUsedError;
  @JsonKey(name: 'chapter_number')
  double? get chapterNumber => throw _privateConstructorUsedError;

  /// Serializes this ChapterDirectoryItem to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChapterDirectoryItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChapterDirectoryItemCopyWith<ChapterDirectoryItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChapterDirectoryItemCopyWith<$Res> {
  factory $ChapterDirectoryItemCopyWith(ChapterDirectoryItem value,
          $Res Function(ChapterDirectoryItem) then) =
      _$ChapterDirectoryItemCopyWithImpl<$Res, ChapterDirectoryItem>;
  @useResult
  $Res call(
      {String id,
      String title,
      String url,
      @JsonKey(name: 'chapter_number') double? chapterNumber});
}

/// @nodoc
class _$ChapterDirectoryItemCopyWithImpl<$Res,
        $Val extends ChapterDirectoryItem>
    implements $ChapterDirectoryItemCopyWith<$Res> {
  _$ChapterDirectoryItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChapterDirectoryItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? url = null,
    Object? chapterNumber = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      url: null == url
          ? _value.url
          : url // ignore: cast_nullable_to_non_nullable
              as String,
      chapterNumber: freezed == chapterNumber
          ? _value.chapterNumber
          : chapterNumber // ignore: cast_nullable_to_non_nullable
              as double?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ChapterDirectoryItemImplCopyWith<$Res>
    implements $ChapterDirectoryItemCopyWith<$Res> {
  factory _$$ChapterDirectoryItemImplCopyWith(_$ChapterDirectoryItemImpl value,
          $Res Function(_$ChapterDirectoryItemImpl) then) =
      __$$ChapterDirectoryItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String url,
      @JsonKey(name: 'chapter_number') double? chapterNumber});
}

/// @nodoc
class __$$ChapterDirectoryItemImplCopyWithImpl<$Res>
    extends _$ChapterDirectoryItemCopyWithImpl<$Res, _$ChapterDirectoryItemImpl>
    implements _$$ChapterDirectoryItemImplCopyWith<$Res> {
  __$$ChapterDirectoryItemImplCopyWithImpl(_$ChapterDirectoryItemImpl _value,
      $Res Function(_$ChapterDirectoryItemImpl) _then)
      : super(_value, _then);

  /// Create a copy of ChapterDirectoryItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? url = null,
    Object? chapterNumber = freezed,
  }) {
    return _then(_$ChapterDirectoryItemImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      url: null == url
          ? _value.url
          : url // ignore: cast_nullable_to_non_nullable
              as String,
      chapterNumber: freezed == chapterNumber
          ? _value.chapterNumber
          : chapterNumber // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ChapterDirectoryItemImpl implements _ChapterDirectoryItem {
  const _$ChapterDirectoryItemImpl(
      {required this.id,
      required this.title,
      required this.url,
      @JsonKey(name: 'chapter_number') this.chapterNumber});

  factory _$ChapterDirectoryItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChapterDirectoryItemImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String url;
  @override
  @JsonKey(name: 'chapter_number')
  final double? chapterNumber;

  @override
  String toString() {
    return 'ChapterDirectoryItem(id: $id, title: $title, url: $url, chapterNumber: $chapterNumber)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChapterDirectoryItemImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.chapterNumber, chapterNumber) ||
                other.chapterNumber == chapterNumber));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, title, url, chapterNumber);

  /// Create a copy of ChapterDirectoryItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChapterDirectoryItemImplCopyWith<_$ChapterDirectoryItemImpl>
      get copyWith =>
          __$$ChapterDirectoryItemImplCopyWithImpl<_$ChapterDirectoryItemImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ChapterDirectoryItemImplToJson(
      this,
    );
  }
}

abstract class _ChapterDirectoryItem implements ChapterDirectoryItem {
  const factory _ChapterDirectoryItem(
          {required final String id,
          required final String title,
          required final String url,
          @JsonKey(name: 'chapter_number') final double? chapterNumber}) =
      _$ChapterDirectoryItemImpl;

  factory _ChapterDirectoryItem.fromJson(Map<String, dynamic> json) =
      _$ChapterDirectoryItemImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get url;
  @override
  @JsonKey(name: 'chapter_number')
  double? get chapterNumber;

  /// Create a copy of ChapterDirectoryItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChapterDirectoryItemImplCopyWith<_$ChapterDirectoryItemImpl>
      get copyWith => throw _privateConstructorUsedError;
}

ChapterListResponse _$ChapterListResponseFromJson(Map<String, dynamic> json) {
  return _ChapterListResponse.fromJson(json);
}

/// @nodoc
mixin _$ChapterListResponse {
  @JsonKey(name: 'source_id')
  String get sourceId => throw _privateConstructorUsedError;
  @JsonKey(name: 'novel_url')
  String get novelUrl => throw _privateConstructorUsedError;
  int get total => throw _privateConstructorUsedError;
  List<ChapterDirectoryItem> get chapters => throw _privateConstructorUsedError;
  @JsonKey(name: 'from_cache')
  bool get fromCache => throw _privateConstructorUsedError;
  @JsonKey(name: 'elapsed_ms')
  double get elapsedMs => throw _privateConstructorUsedError;

  /// Serializes this ChapterListResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChapterListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChapterListResponseCopyWith<ChapterListResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChapterListResponseCopyWith<$Res> {
  factory $ChapterListResponseCopyWith(
          ChapterListResponse value, $Res Function(ChapterListResponse) then) =
      _$ChapterListResponseCopyWithImpl<$Res, ChapterListResponse>;
  @useResult
  $Res call(
      {@JsonKey(name: 'source_id') String sourceId,
      @JsonKey(name: 'novel_url') String novelUrl,
      int total,
      List<ChapterDirectoryItem> chapters,
      @JsonKey(name: 'from_cache') bool fromCache,
      @JsonKey(name: 'elapsed_ms') double elapsedMs});
}

/// @nodoc
class _$ChapterListResponseCopyWithImpl<$Res, $Val extends ChapterListResponse>
    implements $ChapterListResponseCopyWith<$Res> {
  _$ChapterListResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChapterListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sourceId = null,
    Object? novelUrl = null,
    Object? total = null,
    Object? chapters = null,
    Object? fromCache = null,
    Object? elapsedMs = null,
  }) {
    return _then(_value.copyWith(
      sourceId: null == sourceId
          ? _value.sourceId
          : sourceId // ignore: cast_nullable_to_non_nullable
              as String,
      novelUrl: null == novelUrl
          ? _value.novelUrl
          : novelUrl // ignore: cast_nullable_to_non_nullable
              as String,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      chapters: null == chapters
          ? _value.chapters
          : chapters // ignore: cast_nullable_to_non_nullable
              as List<ChapterDirectoryItem>,
      fromCache: null == fromCache
          ? _value.fromCache
          : fromCache // ignore: cast_nullable_to_non_nullable
              as bool,
      elapsedMs: null == elapsedMs
          ? _value.elapsedMs
          : elapsedMs // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ChapterListResponseImplCopyWith<$Res>
    implements $ChapterListResponseCopyWith<$Res> {
  factory _$$ChapterListResponseImplCopyWith(_$ChapterListResponseImpl value,
          $Res Function(_$ChapterListResponseImpl) then) =
      __$$ChapterListResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'source_id') String sourceId,
      @JsonKey(name: 'novel_url') String novelUrl,
      int total,
      List<ChapterDirectoryItem> chapters,
      @JsonKey(name: 'from_cache') bool fromCache,
      @JsonKey(name: 'elapsed_ms') double elapsedMs});
}

/// @nodoc
class __$$ChapterListResponseImplCopyWithImpl<$Res>
    extends _$ChapterListResponseCopyWithImpl<$Res, _$ChapterListResponseImpl>
    implements _$$ChapterListResponseImplCopyWith<$Res> {
  __$$ChapterListResponseImplCopyWithImpl(_$ChapterListResponseImpl _value,
      $Res Function(_$ChapterListResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of ChapterListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sourceId = null,
    Object? novelUrl = null,
    Object? total = null,
    Object? chapters = null,
    Object? fromCache = null,
    Object? elapsedMs = null,
  }) {
    return _then(_$ChapterListResponseImpl(
      sourceId: null == sourceId
          ? _value.sourceId
          : sourceId // ignore: cast_nullable_to_non_nullable
              as String,
      novelUrl: null == novelUrl
          ? _value.novelUrl
          : novelUrl // ignore: cast_nullable_to_non_nullable
              as String,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      chapters: null == chapters
          ? _value._chapters
          : chapters // ignore: cast_nullable_to_non_nullable
              as List<ChapterDirectoryItem>,
      fromCache: null == fromCache
          ? _value.fromCache
          : fromCache // ignore: cast_nullable_to_non_nullable
              as bool,
      elapsedMs: null == elapsedMs
          ? _value.elapsedMs
          : elapsedMs // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ChapterListResponseImpl implements _ChapterListResponse {
  const _$ChapterListResponseImpl(
      {@JsonKey(name: 'source_id') required this.sourceId,
      @JsonKey(name: 'novel_url') required this.novelUrl,
      required this.total,
      required final List<ChapterDirectoryItem> chapters,
      @JsonKey(name: 'from_cache') this.fromCache = false,
      @JsonKey(name: 'elapsed_ms') this.elapsedMs = 0.0})
      : _chapters = chapters;

  factory _$ChapterListResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChapterListResponseImplFromJson(json);

  @override
  @JsonKey(name: 'source_id')
  final String sourceId;
  @override
  @JsonKey(name: 'novel_url')
  final String novelUrl;
  @override
  final int total;
  final List<ChapterDirectoryItem> _chapters;
  @override
  List<ChapterDirectoryItem> get chapters {
    if (_chapters is EqualUnmodifiableListView) return _chapters;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_chapters);
  }

  @override
  @JsonKey(name: 'from_cache')
  final bool fromCache;
  @override
  @JsonKey(name: 'elapsed_ms')
  final double elapsedMs;

  @override
  String toString() {
    return 'ChapterListResponse(sourceId: $sourceId, novelUrl: $novelUrl, total: $total, chapters: $chapters, fromCache: $fromCache, elapsedMs: $elapsedMs)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChapterListResponseImpl &&
            (identical(other.sourceId, sourceId) ||
                other.sourceId == sourceId) &&
            (identical(other.novelUrl, novelUrl) ||
                other.novelUrl == novelUrl) &&
            (identical(other.total, total) || other.total == total) &&
            const DeepCollectionEquality().equals(other._chapters, _chapters) &&
            (identical(other.fromCache, fromCache) ||
                other.fromCache == fromCache) &&
            (identical(other.elapsedMs, elapsedMs) ||
                other.elapsedMs == elapsedMs));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, sourceId, novelUrl, total,
      const DeepCollectionEquality().hash(_chapters), fromCache, elapsedMs);

  /// Create a copy of ChapterListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChapterListResponseImplCopyWith<_$ChapterListResponseImpl> get copyWith =>
      __$$ChapterListResponseImplCopyWithImpl<_$ChapterListResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ChapterListResponseImplToJson(
      this,
    );
  }
}

abstract class _ChapterListResponse implements ChapterListResponse {
  const factory _ChapterListResponse(
          {@JsonKey(name: 'source_id') required final String sourceId,
          @JsonKey(name: 'novel_url') required final String novelUrl,
          required final int total,
          required final List<ChapterDirectoryItem> chapters,
          @JsonKey(name: 'from_cache') final bool fromCache,
          @JsonKey(name: 'elapsed_ms') final double elapsedMs}) =
      _$ChapterListResponseImpl;

  factory _ChapterListResponse.fromJson(Map<String, dynamic> json) =
      _$ChapterListResponseImpl.fromJson;

  @override
  @JsonKey(name: 'source_id')
  String get sourceId;
  @override
  @JsonKey(name: 'novel_url')
  String get novelUrl;
  @override
  int get total;
  @override
  List<ChapterDirectoryItem> get chapters;
  @override
  @JsonKey(name: 'from_cache')
  bool get fromCache;
  @override
  @JsonKey(name: 'elapsed_ms')
  double get elapsedMs;

  /// Create a copy of ChapterListResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChapterListResponseImplCopyWith<_$ChapterListResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
