// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'standardized_chapter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

StandardizedChapter _$StandardizedChapterFromJson(Map<String, dynamic> json) {
  return _StandardizedChapter.fromJson(json);
}

/// @nodoc
mixin _$StandardizedChapter {
  String get title => throw _privateConstructorUsedError;
  @JsonKey(name: 'chapter_number')
  double? get chapterNumber => throw _privateConstructorUsedError;
  List<String> get paragraphs => throw _privateConstructorUsedError;
  @JsonKey(name: 'prev_chapter_url')
  String? get prevChapterUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'next_chapter_url')
  String? get nextChapterUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'source_id')
  String get sourceId => throw _privateConstructorUsedError;
  @JsonKey(name: 'from_cache')
  bool get fromCache => throw _privateConstructorUsedError;
  @JsonKey(name: 'elapsed_ms')
  double get elapsedMs => throw _privateConstructorUsedError;

  /// Serializes this StandardizedChapter to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StandardizedChapter
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StandardizedChapterCopyWith<StandardizedChapter> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StandardizedChapterCopyWith<$Res> {
  factory $StandardizedChapterCopyWith(
          StandardizedChapter value, $Res Function(StandardizedChapter) then) =
      _$StandardizedChapterCopyWithImpl<$Res, StandardizedChapter>;
  @useResult
  $Res call(
      {String title,
      @JsonKey(name: 'chapter_number') double? chapterNumber,
      List<String> paragraphs,
      @JsonKey(name: 'prev_chapter_url') String? prevChapterUrl,
      @JsonKey(name: 'next_chapter_url') String? nextChapterUrl,
      @JsonKey(name: 'source_id') String sourceId,
      @JsonKey(name: 'from_cache') bool fromCache,
      @JsonKey(name: 'elapsed_ms') double elapsedMs});
}

/// @nodoc
class _$StandardizedChapterCopyWithImpl<$Res, $Val extends StandardizedChapter>
    implements $StandardizedChapterCopyWith<$Res> {
  _$StandardizedChapterCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StandardizedChapter
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? title = null,
    Object? chapterNumber = freezed,
    Object? paragraphs = null,
    Object? prevChapterUrl = freezed,
    Object? nextChapterUrl = freezed,
    Object? sourceId = null,
    Object? fromCache = null,
    Object? elapsedMs = null,
  }) {
    return _then(_value.copyWith(
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      chapterNumber: freezed == chapterNumber
          ? _value.chapterNumber
          : chapterNumber // ignore: cast_nullable_to_non_nullable
              as double?,
      paragraphs: null == paragraphs
          ? _value.paragraphs
          : paragraphs // ignore: cast_nullable_to_non_nullable
              as List<String>,
      prevChapterUrl: freezed == prevChapterUrl
          ? _value.prevChapterUrl
          : prevChapterUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      nextChapterUrl: freezed == nextChapterUrl
          ? _value.nextChapterUrl
          : nextChapterUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      sourceId: null == sourceId
          ? _value.sourceId
          : sourceId // ignore: cast_nullable_to_non_nullable
              as String,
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
abstract class _$$StandardizedChapterImplCopyWith<$Res>
    implements $StandardizedChapterCopyWith<$Res> {
  factory _$$StandardizedChapterImplCopyWith(_$StandardizedChapterImpl value,
          $Res Function(_$StandardizedChapterImpl) then) =
      __$$StandardizedChapterImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String title,
      @JsonKey(name: 'chapter_number') double? chapterNumber,
      List<String> paragraphs,
      @JsonKey(name: 'prev_chapter_url') String? prevChapterUrl,
      @JsonKey(name: 'next_chapter_url') String? nextChapterUrl,
      @JsonKey(name: 'source_id') String sourceId,
      @JsonKey(name: 'from_cache') bool fromCache,
      @JsonKey(name: 'elapsed_ms') double elapsedMs});
}

/// @nodoc
class __$$StandardizedChapterImplCopyWithImpl<$Res>
    extends _$StandardizedChapterCopyWithImpl<$Res, _$StandardizedChapterImpl>
    implements _$$StandardizedChapterImplCopyWith<$Res> {
  __$$StandardizedChapterImplCopyWithImpl(_$StandardizedChapterImpl _value,
      $Res Function(_$StandardizedChapterImpl) _then)
      : super(_value, _then);

  /// Create a copy of StandardizedChapter
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? title = null,
    Object? chapterNumber = freezed,
    Object? paragraphs = null,
    Object? prevChapterUrl = freezed,
    Object? nextChapterUrl = freezed,
    Object? sourceId = null,
    Object? fromCache = null,
    Object? elapsedMs = null,
  }) {
    return _then(_$StandardizedChapterImpl(
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      chapterNumber: freezed == chapterNumber
          ? _value.chapterNumber
          : chapterNumber // ignore: cast_nullable_to_non_nullable
              as double?,
      paragraphs: null == paragraphs
          ? _value._paragraphs
          : paragraphs // ignore: cast_nullable_to_non_nullable
              as List<String>,
      prevChapterUrl: freezed == prevChapterUrl
          ? _value.prevChapterUrl
          : prevChapterUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      nextChapterUrl: freezed == nextChapterUrl
          ? _value.nextChapterUrl
          : nextChapterUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      sourceId: null == sourceId
          ? _value.sourceId
          : sourceId // ignore: cast_nullable_to_non_nullable
              as String,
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
class _$StandardizedChapterImpl implements _StandardizedChapter {
  const _$StandardizedChapterImpl(
      {required this.title,
      @JsonKey(name: 'chapter_number') this.chapterNumber,
      required final List<String> paragraphs,
      @JsonKey(name: 'prev_chapter_url') this.prevChapterUrl,
      @JsonKey(name: 'next_chapter_url') this.nextChapterUrl,
      @JsonKey(name: 'source_id') required this.sourceId,
      @JsonKey(name: 'from_cache') this.fromCache = false,
      @JsonKey(name: 'elapsed_ms') this.elapsedMs = 0.0})
      : _paragraphs = paragraphs;

  factory _$StandardizedChapterImpl.fromJson(Map<String, dynamic> json) =>
      _$$StandardizedChapterImplFromJson(json);

  @override
  final String title;
  @override
  @JsonKey(name: 'chapter_number')
  final double? chapterNumber;
  final List<String> _paragraphs;
  @override
  List<String> get paragraphs {
    if (_paragraphs is EqualUnmodifiableListView) return _paragraphs;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_paragraphs);
  }

  @override
  @JsonKey(name: 'prev_chapter_url')
  final String? prevChapterUrl;
  @override
  @JsonKey(name: 'next_chapter_url')
  final String? nextChapterUrl;
  @override
  @JsonKey(name: 'source_id')
  final String sourceId;
  @override
  @JsonKey(name: 'from_cache')
  final bool fromCache;
  @override
  @JsonKey(name: 'elapsed_ms')
  final double elapsedMs;

  @override
  String toString() {
    return 'StandardizedChapter(title: $title, chapterNumber: $chapterNumber, paragraphs: $paragraphs, prevChapterUrl: $prevChapterUrl, nextChapterUrl: $nextChapterUrl, sourceId: $sourceId, fromCache: $fromCache, elapsedMs: $elapsedMs)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StandardizedChapterImpl &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.chapterNumber, chapterNumber) ||
                other.chapterNumber == chapterNumber) &&
            const DeepCollectionEquality()
                .equals(other._paragraphs, _paragraphs) &&
            (identical(other.prevChapterUrl, prevChapterUrl) ||
                other.prevChapterUrl == prevChapterUrl) &&
            (identical(other.nextChapterUrl, nextChapterUrl) ||
                other.nextChapterUrl == nextChapterUrl) &&
            (identical(other.sourceId, sourceId) ||
                other.sourceId == sourceId) &&
            (identical(other.fromCache, fromCache) ||
                other.fromCache == fromCache) &&
            (identical(other.elapsedMs, elapsedMs) ||
                other.elapsedMs == elapsedMs));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      title,
      chapterNumber,
      const DeepCollectionEquality().hash(_paragraphs),
      prevChapterUrl,
      nextChapterUrl,
      sourceId,
      fromCache,
      elapsedMs);

  /// Create a copy of StandardizedChapter
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StandardizedChapterImplCopyWith<_$StandardizedChapterImpl> get copyWith =>
      __$$StandardizedChapterImplCopyWithImpl<_$StandardizedChapterImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$StandardizedChapterImplToJson(
      this,
    );
  }
}

abstract class _StandardizedChapter implements StandardizedChapter {
  const factory _StandardizedChapter(
          {required final String title,
          @JsonKey(name: 'chapter_number') final double? chapterNumber,
          required final List<String> paragraphs,
          @JsonKey(name: 'prev_chapter_url') final String? prevChapterUrl,
          @JsonKey(name: 'next_chapter_url') final String? nextChapterUrl,
          @JsonKey(name: 'source_id') required final String sourceId,
          @JsonKey(name: 'from_cache') final bool fromCache,
          @JsonKey(name: 'elapsed_ms') final double elapsedMs}) =
      _$StandardizedChapterImpl;

  factory _StandardizedChapter.fromJson(Map<String, dynamic> json) =
      _$StandardizedChapterImpl.fromJson;

  @override
  String get title;
  @override
  @JsonKey(name: 'chapter_number')
  double? get chapterNumber;
  @override
  List<String> get paragraphs;
  @override
  @JsonKey(name: 'prev_chapter_url')
  String? get prevChapterUrl;
  @override
  @JsonKey(name: 'next_chapter_url')
  String? get nextChapterUrl;
  @override
  @JsonKey(name: 'source_id')
  String get sourceId;
  @override
  @JsonKey(name: 'from_cache')
  bool get fromCache;
  @override
  @JsonKey(name: 'elapsed_ms')
  double get elapsedMs;

  /// Create a copy of StandardizedChapter
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StandardizedChapterImplCopyWith<_$StandardizedChapterImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
