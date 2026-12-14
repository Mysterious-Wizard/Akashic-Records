// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ingest_payloads.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

IngestChapterRequest _$IngestChapterRequestFromJson(Map<String, dynamic> json) {
  return _IngestChapterRequest.fromJson(json);
}

/// @nodoc
mixin _$IngestChapterRequest {
  @JsonKey(name: 'source_id')
  String get sourceId => throw _privateConstructorUsedError;
  @JsonKey(name: 'chapter_url')
  String get chapterUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'raw_html')
  String get rawHtml => throw _privateConstructorUsedError;
  @JsonKey(name: 'novel_title')
  String get novelTitle => throw _privateConstructorUsedError;

  /// Serializes this IngestChapterRequest to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of IngestChapterRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $IngestChapterRequestCopyWith<IngestChapterRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IngestChapterRequestCopyWith<$Res> {
  factory $IngestChapterRequestCopyWith(IngestChapterRequest value,
          $Res Function(IngestChapterRequest) then) =
      _$IngestChapterRequestCopyWithImpl<$Res, IngestChapterRequest>;
  @useResult
  $Res call(
      {@JsonKey(name: 'source_id') String sourceId,
      @JsonKey(name: 'chapter_url') String chapterUrl,
      @JsonKey(name: 'raw_html') String rawHtml,
      @JsonKey(name: 'novel_title') String novelTitle});
}

/// @nodoc
class _$IngestChapterRequestCopyWithImpl<$Res,
        $Val extends IngestChapterRequest>
    implements $IngestChapterRequestCopyWith<$Res> {
  _$IngestChapterRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of IngestChapterRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sourceId = null,
    Object? chapterUrl = null,
    Object? rawHtml = null,
    Object? novelTitle = null,
  }) {
    return _then(_value.copyWith(
      sourceId: null == sourceId
          ? _value.sourceId
          : sourceId // ignore: cast_nullable_to_non_nullable
              as String,
      chapterUrl: null == chapterUrl
          ? _value.chapterUrl
          : chapterUrl // ignore: cast_nullable_to_non_nullable
              as String,
      rawHtml: null == rawHtml
          ? _value.rawHtml
          : rawHtml // ignore: cast_nullable_to_non_nullable
              as String,
      novelTitle: null == novelTitle
          ? _value.novelTitle
          : novelTitle // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$IngestChapterRequestImplCopyWith<$Res>
    implements $IngestChapterRequestCopyWith<$Res> {
  factory _$$IngestChapterRequestImplCopyWith(_$IngestChapterRequestImpl value,
          $Res Function(_$IngestChapterRequestImpl) then) =
      __$$IngestChapterRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'source_id') String sourceId,
      @JsonKey(name: 'chapter_url') String chapterUrl,
      @JsonKey(name: 'raw_html') String rawHtml,
      @JsonKey(name: 'novel_title') String novelTitle});
}

/// @nodoc
class __$$IngestChapterRequestImplCopyWithImpl<$Res>
    extends _$IngestChapterRequestCopyWithImpl<$Res, _$IngestChapterRequestImpl>
    implements _$$IngestChapterRequestImplCopyWith<$Res> {
  __$$IngestChapterRequestImplCopyWithImpl(_$IngestChapterRequestImpl _value,
      $Res Function(_$IngestChapterRequestImpl) _then)
      : super(_value, _then);

  /// Create a copy of IngestChapterRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sourceId = null,
    Object? chapterUrl = null,
    Object? rawHtml = null,
    Object? novelTitle = null,
  }) {
    return _then(_$IngestChapterRequestImpl(
      sourceId: null == sourceId
          ? _value.sourceId
          : sourceId // ignore: cast_nullable_to_non_nullable
              as String,
      chapterUrl: null == chapterUrl
          ? _value.chapterUrl
          : chapterUrl // ignore: cast_nullable_to_non_nullable
              as String,
      rawHtml: null == rawHtml
          ? _value.rawHtml
          : rawHtml // ignore: cast_nullable_to_non_nullable
              as String,
      novelTitle: null == novelTitle
          ? _value.novelTitle
          : novelTitle // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$IngestChapterRequestImpl implements _IngestChapterRequest {
  const _$IngestChapterRequestImpl(
      {@JsonKey(name: 'source_id') required this.sourceId,
      @JsonKey(name: 'chapter_url') required this.chapterUrl,
      @JsonKey(name: 'raw_html') required this.rawHtml,
      @JsonKey(name: 'novel_title') this.novelTitle = ''});

  factory _$IngestChapterRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$IngestChapterRequestImplFromJson(json);

  @override
  @JsonKey(name: 'source_id')
  final String sourceId;
  @override
  @JsonKey(name: 'chapter_url')
  final String chapterUrl;
  @override
  @JsonKey(name: 'raw_html')
  final String rawHtml;
  @override
  @JsonKey(name: 'novel_title')
  final String novelTitle;

  @override
  String toString() {
    return 'IngestChapterRequest(sourceId: $sourceId, chapterUrl: $chapterUrl, rawHtml: $rawHtml, novelTitle: $novelTitle)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IngestChapterRequestImpl &&
            (identical(other.sourceId, sourceId) ||
                other.sourceId == sourceId) &&
            (identical(other.chapterUrl, chapterUrl) ||
                other.chapterUrl == chapterUrl) &&
            (identical(other.rawHtml, rawHtml) || other.rawHtml == rawHtml) &&
            (identical(other.novelTitle, novelTitle) ||
                other.novelTitle == novelTitle));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, sourceId, chapterUrl, rawHtml, novelTitle);

  /// Create a copy of IngestChapterRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IngestChapterRequestImplCopyWith<_$IngestChapterRequestImpl>
      get copyWith =>
          __$$IngestChapterRequestImplCopyWithImpl<_$IngestChapterRequestImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IngestChapterRequestImplToJson(
      this,
    );
  }
}

abstract class _IngestChapterRequest implements IngestChapterRequest {
  const factory _IngestChapterRequest(
          {@JsonKey(name: 'source_id') required final String sourceId,
          @JsonKey(name: 'chapter_url') required final String chapterUrl,
          @JsonKey(name: 'raw_html') required final String rawHtml,
          @JsonKey(name: 'novel_title') final String novelTitle}) =
      _$IngestChapterRequestImpl;

  factory _IngestChapterRequest.fromJson(Map<String, dynamic> json) =
      _$IngestChapterRequestImpl.fromJson;

  @override
  @JsonKey(name: 'source_id')
  String get sourceId;
  @override
  @JsonKey(name: 'chapter_url')
  String get chapterUrl;
  @override
  @JsonKey(name: 'raw_html')
  String get rawHtml;
  @override
  @JsonKey(name: 'novel_title')
  String get novelTitle;

  /// Create a copy of IngestChapterRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IngestChapterRequestImplCopyWith<_$IngestChapterRequestImpl>
      get copyWith => throw _privateConstructorUsedError;
}

IngestChapterListRequest _$IngestChapterListRequestFromJson(
    Map<String, dynamic> json) {
  return _IngestChapterListRequest.fromJson(json);
}

/// @nodoc
mixin _$IngestChapterListRequest {
  @JsonKey(name: 'source_id')
  String get sourceId => throw _privateConstructorUsedError;
  @JsonKey(name: 'novel_url')
  String get novelUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'raw_html')
  String get rawHtml => throw _privateConstructorUsedError;
  String? get title => throw _privateConstructorUsedError;

  /// Serializes this IngestChapterListRequest to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of IngestChapterListRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $IngestChapterListRequestCopyWith<IngestChapterListRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IngestChapterListRequestCopyWith<$Res> {
  factory $IngestChapterListRequestCopyWith(IngestChapterListRequest value,
          $Res Function(IngestChapterListRequest) then) =
      _$IngestChapterListRequestCopyWithImpl<$Res, IngestChapterListRequest>;
  @useResult
  $Res call(
      {@JsonKey(name: 'source_id') String sourceId,
      @JsonKey(name: 'novel_url') String novelUrl,
      @JsonKey(name: 'raw_html') String rawHtml,
      String? title});
}

/// @nodoc
class _$IngestChapterListRequestCopyWithImpl<$Res,
        $Val extends IngestChapterListRequest>
    implements $IngestChapterListRequestCopyWith<$Res> {
  _$IngestChapterListRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of IngestChapterListRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sourceId = null,
    Object? novelUrl = null,
    Object? rawHtml = null,
    Object? title = freezed,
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
      rawHtml: null == rawHtml
          ? _value.rawHtml
          : rawHtml // ignore: cast_nullable_to_non_nullable
              as String,
      title: freezed == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$IngestChapterListRequestImplCopyWith<$Res>
    implements $IngestChapterListRequestCopyWith<$Res> {
  factory _$$IngestChapterListRequestImplCopyWith(
          _$IngestChapterListRequestImpl value,
          $Res Function(_$IngestChapterListRequestImpl) then) =
      __$$IngestChapterListRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'source_id') String sourceId,
      @JsonKey(name: 'novel_url') String novelUrl,
      @JsonKey(name: 'raw_html') String rawHtml,
      String? title});
}

/// @nodoc
class __$$IngestChapterListRequestImplCopyWithImpl<$Res>
    extends _$IngestChapterListRequestCopyWithImpl<$Res,
        _$IngestChapterListRequestImpl>
    implements _$$IngestChapterListRequestImplCopyWith<$Res> {
  __$$IngestChapterListRequestImplCopyWithImpl(
      _$IngestChapterListRequestImpl _value,
      $Res Function(_$IngestChapterListRequestImpl) _then)
      : super(_value, _then);

  /// Create a copy of IngestChapterListRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sourceId = null,
    Object? novelUrl = null,
    Object? rawHtml = null,
    Object? title = freezed,
  }) {
    return _then(_$IngestChapterListRequestImpl(
      sourceId: null == sourceId
          ? _value.sourceId
          : sourceId // ignore: cast_nullable_to_non_nullable
              as String,
      novelUrl: null == novelUrl
          ? _value.novelUrl
          : novelUrl // ignore: cast_nullable_to_non_nullable
              as String,
      rawHtml: null == rawHtml
          ? _value.rawHtml
          : rawHtml // ignore: cast_nullable_to_non_nullable
              as String,
      title: freezed == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$IngestChapterListRequestImpl implements _IngestChapterListRequest {
  const _$IngestChapterListRequestImpl(
      {@JsonKey(name: 'source_id') required this.sourceId,
      @JsonKey(name: 'novel_url') required this.novelUrl,
      @JsonKey(name: 'raw_html') required this.rawHtml,
      this.title});

  factory _$IngestChapterListRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$IngestChapterListRequestImplFromJson(json);

  @override
  @JsonKey(name: 'source_id')
  final String sourceId;
  @override
  @JsonKey(name: 'novel_url')
  final String novelUrl;
  @override
  @JsonKey(name: 'raw_html')
  final String rawHtml;
  @override
  final String? title;

  @override
  String toString() {
    return 'IngestChapterListRequest(sourceId: $sourceId, novelUrl: $novelUrl, rawHtml: $rawHtml, title: $title)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IngestChapterListRequestImpl &&
            (identical(other.sourceId, sourceId) ||
                other.sourceId == sourceId) &&
            (identical(other.novelUrl, novelUrl) ||
                other.novelUrl == novelUrl) &&
            (identical(other.rawHtml, rawHtml) || other.rawHtml == rawHtml) &&
            (identical(other.title, title) || other.title == title));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, sourceId, novelUrl, rawHtml, title);

  /// Create a copy of IngestChapterListRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IngestChapterListRequestImplCopyWith<_$IngestChapterListRequestImpl>
      get copyWith => __$$IngestChapterListRequestImplCopyWithImpl<
          _$IngestChapterListRequestImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IngestChapterListRequestImplToJson(
      this,
    );
  }
}

abstract class _IngestChapterListRequest implements IngestChapterListRequest {
  const factory _IngestChapterListRequest(
      {@JsonKey(name: 'source_id') required final String sourceId,
      @JsonKey(name: 'novel_url') required final String novelUrl,
      @JsonKey(name: 'raw_html') required final String rawHtml,
      final String? title}) = _$IngestChapterListRequestImpl;

  factory _IngestChapterListRequest.fromJson(Map<String, dynamic> json) =
      _$IngestChapterListRequestImpl.fromJson;

  @override
  @JsonKey(name: 'source_id')
  String get sourceId;
  @override
  @JsonKey(name: 'novel_url')
  String get novelUrl;
  @override
  @JsonKey(name: 'raw_html')
  String get rawHtml;
  @override
  String? get title;

  /// Create a copy of IngestChapterListRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IngestChapterListRequestImplCopyWith<_$IngestChapterListRequestImpl>
      get copyWith => throw _privateConstructorUsedError;
}

IngestSearchRequest _$IngestSearchRequestFromJson(Map<String, dynamic> json) {
  return _IngestSearchRequest.fromJson(json);
}

/// @nodoc
mixin _$IngestSearchRequest {
  @JsonKey(name: 'source_id')
  String get sourceId => throw _privateConstructorUsedError;
  String get query => throw _privateConstructorUsedError;
  @JsonKey(name: 'raw_html')
  String get rawHtml => throw _privateConstructorUsedError;

  /// Serializes this IngestSearchRequest to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of IngestSearchRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $IngestSearchRequestCopyWith<IngestSearchRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IngestSearchRequestCopyWith<$Res> {
  factory $IngestSearchRequestCopyWith(
          IngestSearchRequest value, $Res Function(IngestSearchRequest) then) =
      _$IngestSearchRequestCopyWithImpl<$Res, IngestSearchRequest>;
  @useResult
  $Res call(
      {@JsonKey(name: 'source_id') String sourceId,
      String query,
      @JsonKey(name: 'raw_html') String rawHtml});
}

/// @nodoc
class _$IngestSearchRequestCopyWithImpl<$Res, $Val extends IngestSearchRequest>
    implements $IngestSearchRequestCopyWith<$Res> {
  _$IngestSearchRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of IngestSearchRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sourceId = null,
    Object? query = null,
    Object? rawHtml = null,
  }) {
    return _then(_value.copyWith(
      sourceId: null == sourceId
          ? _value.sourceId
          : sourceId // ignore: cast_nullable_to_non_nullable
              as String,
      query: null == query
          ? _value.query
          : query // ignore: cast_nullable_to_non_nullable
              as String,
      rawHtml: null == rawHtml
          ? _value.rawHtml
          : rawHtml // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$IngestSearchRequestImplCopyWith<$Res>
    implements $IngestSearchRequestCopyWith<$Res> {
  factory _$$IngestSearchRequestImplCopyWith(_$IngestSearchRequestImpl value,
          $Res Function(_$IngestSearchRequestImpl) then) =
      __$$IngestSearchRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'source_id') String sourceId,
      String query,
      @JsonKey(name: 'raw_html') String rawHtml});
}

/// @nodoc
class __$$IngestSearchRequestImplCopyWithImpl<$Res>
    extends _$IngestSearchRequestCopyWithImpl<$Res, _$IngestSearchRequestImpl>
    implements _$$IngestSearchRequestImplCopyWith<$Res> {
  __$$IngestSearchRequestImplCopyWithImpl(_$IngestSearchRequestImpl _value,
      $Res Function(_$IngestSearchRequestImpl) _then)
      : super(_value, _then);

  /// Create a copy of IngestSearchRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sourceId = null,
    Object? query = null,
    Object? rawHtml = null,
  }) {
    return _then(_$IngestSearchRequestImpl(
      sourceId: null == sourceId
          ? _value.sourceId
          : sourceId // ignore: cast_nullable_to_non_nullable
              as String,
      query: null == query
          ? _value.query
          : query // ignore: cast_nullable_to_non_nullable
              as String,
      rawHtml: null == rawHtml
          ? _value.rawHtml
          : rawHtml // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$IngestSearchRequestImpl implements _IngestSearchRequest {
  const _$IngestSearchRequestImpl(
      {@JsonKey(name: 'source_id') required this.sourceId,
      required this.query,
      @JsonKey(name: 'raw_html') required this.rawHtml});

  factory _$IngestSearchRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$IngestSearchRequestImplFromJson(json);

  @override
  @JsonKey(name: 'source_id')
  final String sourceId;
  @override
  final String query;
  @override
  @JsonKey(name: 'raw_html')
  final String rawHtml;

  @override
  String toString() {
    return 'IngestSearchRequest(sourceId: $sourceId, query: $query, rawHtml: $rawHtml)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IngestSearchRequestImpl &&
            (identical(other.sourceId, sourceId) ||
                other.sourceId == sourceId) &&
            (identical(other.query, query) || other.query == query) &&
            (identical(other.rawHtml, rawHtml) || other.rawHtml == rawHtml));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, sourceId, query, rawHtml);

  /// Create a copy of IngestSearchRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IngestSearchRequestImplCopyWith<_$IngestSearchRequestImpl> get copyWith =>
      __$$IngestSearchRequestImplCopyWithImpl<_$IngestSearchRequestImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IngestSearchRequestImplToJson(
      this,
    );
  }
}

abstract class _IngestSearchRequest implements IngestSearchRequest {
  const factory _IngestSearchRequest(
          {@JsonKey(name: 'source_id') required final String sourceId,
          required final String query,
          @JsonKey(name: 'raw_html') required final String rawHtml}) =
      _$IngestSearchRequestImpl;

  factory _IngestSearchRequest.fromJson(Map<String, dynamic> json) =
      _$IngestSearchRequestImpl.fromJson;

  @override
  @JsonKey(name: 'source_id')
  String get sourceId;
  @override
  String get query;
  @override
  @JsonKey(name: 'raw_html')
  String get rawHtml;

  /// Create a copy of IngestSearchRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IngestSearchRequestImplCopyWith<_$IngestSearchRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
