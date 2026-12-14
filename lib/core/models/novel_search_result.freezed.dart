// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'novel_search_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

NovelSearchResult _$NovelSearchResultFromJson(Map<String, dynamic> json) {
  return _NovelSearchResult.fromJson(json);
}

/// @nodoc
mixin _$NovelSearchResult {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get url => throw _privateConstructorUsedError;
  @JsonKey(name: 'cover_url')
  String? get coverUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'source_id')
  String get sourceId => throw _privateConstructorUsedError;
  @JsonKey(name: 'latest_chapter')
  String? get latestChapter => throw _privateConstructorUsedError;

  /// Serializes this NovelSearchResult to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of NovelSearchResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NovelSearchResultCopyWith<NovelSearchResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NovelSearchResultCopyWith<$Res> {
  factory $NovelSearchResultCopyWith(
          NovelSearchResult value, $Res Function(NovelSearchResult) then) =
      _$NovelSearchResultCopyWithImpl<$Res, NovelSearchResult>;
  @useResult
  $Res call(
      {String id,
      String title,
      String url,
      @JsonKey(name: 'cover_url') String? coverUrl,
      @JsonKey(name: 'source_id') String sourceId,
      @JsonKey(name: 'latest_chapter') String? latestChapter});
}

/// @nodoc
class _$NovelSearchResultCopyWithImpl<$Res, $Val extends NovelSearchResult>
    implements $NovelSearchResultCopyWith<$Res> {
  _$NovelSearchResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NovelSearchResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? url = null,
    Object? coverUrl = freezed,
    Object? sourceId = null,
    Object? latestChapter = freezed,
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
      coverUrl: freezed == coverUrl
          ? _value.coverUrl
          : coverUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      sourceId: null == sourceId
          ? _value.sourceId
          : sourceId // ignore: cast_nullable_to_non_nullable
              as String,
      latestChapter: freezed == latestChapter
          ? _value.latestChapter
          : latestChapter // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NovelSearchResultImplCopyWith<$Res>
    implements $NovelSearchResultCopyWith<$Res> {
  factory _$$NovelSearchResultImplCopyWith(_$NovelSearchResultImpl value,
          $Res Function(_$NovelSearchResultImpl) then) =
      __$$NovelSearchResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String url,
      @JsonKey(name: 'cover_url') String? coverUrl,
      @JsonKey(name: 'source_id') String sourceId,
      @JsonKey(name: 'latest_chapter') String? latestChapter});
}

/// @nodoc
class __$$NovelSearchResultImplCopyWithImpl<$Res>
    extends _$NovelSearchResultCopyWithImpl<$Res, _$NovelSearchResultImpl>
    implements _$$NovelSearchResultImplCopyWith<$Res> {
  __$$NovelSearchResultImplCopyWithImpl(_$NovelSearchResultImpl _value,
      $Res Function(_$NovelSearchResultImpl) _then)
      : super(_value, _then);

  /// Create a copy of NovelSearchResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? url = null,
    Object? coverUrl = freezed,
    Object? sourceId = null,
    Object? latestChapter = freezed,
  }) {
    return _then(_$NovelSearchResultImpl(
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
      coverUrl: freezed == coverUrl
          ? _value.coverUrl
          : coverUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      sourceId: null == sourceId
          ? _value.sourceId
          : sourceId // ignore: cast_nullable_to_non_nullable
              as String,
      latestChapter: freezed == latestChapter
          ? _value.latestChapter
          : latestChapter // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$NovelSearchResultImpl implements _NovelSearchResult {
  const _$NovelSearchResultImpl(
      {required this.id,
      required this.title,
      required this.url,
      @JsonKey(name: 'cover_url') this.coverUrl,
      @JsonKey(name: 'source_id') required this.sourceId,
      @JsonKey(name: 'latest_chapter') this.latestChapter});

  factory _$NovelSearchResultImpl.fromJson(Map<String, dynamic> json) =>
      _$$NovelSearchResultImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String url;
  @override
  @JsonKey(name: 'cover_url')
  final String? coverUrl;
  @override
  @JsonKey(name: 'source_id')
  final String sourceId;
  @override
  @JsonKey(name: 'latest_chapter')
  final String? latestChapter;

  @override
  String toString() {
    return 'NovelSearchResult(id: $id, title: $title, url: $url, coverUrl: $coverUrl, sourceId: $sourceId, latestChapter: $latestChapter)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NovelSearchResultImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.coverUrl, coverUrl) ||
                other.coverUrl == coverUrl) &&
            (identical(other.sourceId, sourceId) ||
                other.sourceId == sourceId) &&
            (identical(other.latestChapter, latestChapter) ||
                other.latestChapter == latestChapter));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, title, url, coverUrl, sourceId, latestChapter);

  /// Create a copy of NovelSearchResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NovelSearchResultImplCopyWith<_$NovelSearchResultImpl> get copyWith =>
      __$$NovelSearchResultImplCopyWithImpl<_$NovelSearchResultImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NovelSearchResultImplToJson(
      this,
    );
  }
}

abstract class _NovelSearchResult implements NovelSearchResult {
  const factory _NovelSearchResult(
          {required final String id,
          required final String title,
          required final String url,
          @JsonKey(name: 'cover_url') final String? coverUrl,
          @JsonKey(name: 'source_id') required final String sourceId,
          @JsonKey(name: 'latest_chapter') final String? latestChapter}) =
      _$NovelSearchResultImpl;

  factory _NovelSearchResult.fromJson(Map<String, dynamic> json) =
      _$NovelSearchResultImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get url;
  @override
  @JsonKey(name: 'cover_url')
  String? get coverUrl;
  @override
  @JsonKey(name: 'source_id')
  String get sourceId;
  @override
  @JsonKey(name: 'latest_chapter')
  String? get latestChapter;

  /// Create a copy of NovelSearchResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NovelSearchResultImplCopyWith<_$NovelSearchResultImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SearchResponse _$SearchResponseFromJson(Map<String, dynamic> json) {
  return _SearchResponse.fromJson(json);
}

/// @nodoc
mixin _$SearchResponse {
  String get query => throw _privateConstructorUsedError;
  int get total => throw _privateConstructorUsedError;
  List<NovelSearchResult> get results => throw _privateConstructorUsedError;
  @JsonKey(name: 'from_cache')
  bool get fromCache => throw _privateConstructorUsedError;
  @JsonKey(name: 'elapsed_ms')
  double get elapsedMs => throw _privateConstructorUsedError;

  /// Serializes this SearchResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SearchResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SearchResponseCopyWith<SearchResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SearchResponseCopyWith<$Res> {
  factory $SearchResponseCopyWith(
          SearchResponse value, $Res Function(SearchResponse) then) =
      _$SearchResponseCopyWithImpl<$Res, SearchResponse>;
  @useResult
  $Res call(
      {String query,
      int total,
      List<NovelSearchResult> results,
      @JsonKey(name: 'from_cache') bool fromCache,
      @JsonKey(name: 'elapsed_ms') double elapsedMs});
}

/// @nodoc
class _$SearchResponseCopyWithImpl<$Res, $Val extends SearchResponse>
    implements $SearchResponseCopyWith<$Res> {
  _$SearchResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SearchResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? query = null,
    Object? total = null,
    Object? results = null,
    Object? fromCache = null,
    Object? elapsedMs = null,
  }) {
    return _then(_value.copyWith(
      query: null == query
          ? _value.query
          : query // ignore: cast_nullable_to_non_nullable
              as String,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      results: null == results
          ? _value.results
          : results // ignore: cast_nullable_to_non_nullable
              as List<NovelSearchResult>,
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
abstract class _$$SearchResponseImplCopyWith<$Res>
    implements $SearchResponseCopyWith<$Res> {
  factory _$$SearchResponseImplCopyWith(_$SearchResponseImpl value,
          $Res Function(_$SearchResponseImpl) then) =
      __$$SearchResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String query,
      int total,
      List<NovelSearchResult> results,
      @JsonKey(name: 'from_cache') bool fromCache,
      @JsonKey(name: 'elapsed_ms') double elapsedMs});
}

/// @nodoc
class __$$SearchResponseImplCopyWithImpl<$Res>
    extends _$SearchResponseCopyWithImpl<$Res, _$SearchResponseImpl>
    implements _$$SearchResponseImplCopyWith<$Res> {
  __$$SearchResponseImplCopyWithImpl(
      _$SearchResponseImpl _value, $Res Function(_$SearchResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of SearchResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? query = null,
    Object? total = null,
    Object? results = null,
    Object? fromCache = null,
    Object? elapsedMs = null,
  }) {
    return _then(_$SearchResponseImpl(
      query: null == query
          ? _value.query
          : query // ignore: cast_nullable_to_non_nullable
              as String,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      results: null == results
          ? _value._results
          : results // ignore: cast_nullable_to_non_nullable
              as List<NovelSearchResult>,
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
class _$SearchResponseImpl implements _SearchResponse {
  const _$SearchResponseImpl(
      {required this.query,
      required this.total,
      required final List<NovelSearchResult> results,
      @JsonKey(name: 'from_cache') this.fromCache = false,
      @JsonKey(name: 'elapsed_ms') this.elapsedMs = 0.0})
      : _results = results;

  factory _$SearchResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$SearchResponseImplFromJson(json);

  @override
  final String query;
  @override
  final int total;
  final List<NovelSearchResult> _results;
  @override
  List<NovelSearchResult> get results {
    if (_results is EqualUnmodifiableListView) return _results;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_results);
  }

  @override
  @JsonKey(name: 'from_cache')
  final bool fromCache;
  @override
  @JsonKey(name: 'elapsed_ms')
  final double elapsedMs;

  @override
  String toString() {
    return 'SearchResponse(query: $query, total: $total, results: $results, fromCache: $fromCache, elapsedMs: $elapsedMs)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SearchResponseImpl &&
            (identical(other.query, query) || other.query == query) &&
            (identical(other.total, total) || other.total == total) &&
            const DeepCollectionEquality().equals(other._results, _results) &&
            (identical(other.fromCache, fromCache) ||
                other.fromCache == fromCache) &&
            (identical(other.elapsedMs, elapsedMs) ||
                other.elapsedMs == elapsedMs));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, query, total,
      const DeepCollectionEquality().hash(_results), fromCache, elapsedMs);

  /// Create a copy of SearchResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SearchResponseImplCopyWith<_$SearchResponseImpl> get copyWith =>
      __$$SearchResponseImplCopyWithImpl<_$SearchResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SearchResponseImplToJson(
      this,
    );
  }
}

abstract class _SearchResponse implements SearchResponse {
  const factory _SearchResponse(
          {required final String query,
          required final int total,
          required final List<NovelSearchResult> results,
          @JsonKey(name: 'from_cache') final bool fromCache,
          @JsonKey(name: 'elapsed_ms') final double elapsedMs}) =
      _$SearchResponseImpl;

  factory _SearchResponse.fromJson(Map<String, dynamic> json) =
      _$SearchResponseImpl.fromJson;

  @override
  String get query;
  @override
  int get total;
  @override
  List<NovelSearchResult> get results;
  @override
  @JsonKey(name: 'from_cache')
  bool get fromCache;
  @override
  @JsonKey(name: 'elapsed_ms')
  double get elapsedMs;

  /// Create a copy of SearchResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SearchResponseImplCopyWith<_$SearchResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
