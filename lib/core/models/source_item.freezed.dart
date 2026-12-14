// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'source_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SourceItem _$SourceItemFromJson(Map<String, dynamic> json) {
  return _SourceItem.fromJson(json);
}

/// @nodoc
mixin _$SourceItem {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  @JsonKey(name: 'base_url')
  String get baseUrl => throw _privateConstructorUsedError;
  bool get enabled => throw _privateConstructorUsedError;

  /// Serializes this SourceItem to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SourceItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SourceItemCopyWith<SourceItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SourceItemCopyWith<$Res> {
  factory $SourceItemCopyWith(
          SourceItem value, $Res Function(SourceItem) then) =
      _$SourceItemCopyWithImpl<$Res, SourceItem>;
  @useResult
  $Res call(
      {String id,
      String name,
      @JsonKey(name: 'base_url') String baseUrl,
      bool enabled});
}

/// @nodoc
class _$SourceItemCopyWithImpl<$Res, $Val extends SourceItem>
    implements $SourceItemCopyWith<$Res> {
  _$SourceItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SourceItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? baseUrl = null,
    Object? enabled = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      baseUrl: null == baseUrl
          ? _value.baseUrl
          : baseUrl // ignore: cast_nullable_to_non_nullable
              as String,
      enabled: null == enabled
          ? _value.enabled
          : enabled // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SourceItemImplCopyWith<$Res>
    implements $SourceItemCopyWith<$Res> {
  factory _$$SourceItemImplCopyWith(
          _$SourceItemImpl value, $Res Function(_$SourceItemImpl) then) =
      __$$SourceItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      @JsonKey(name: 'base_url') String baseUrl,
      bool enabled});
}

/// @nodoc
class __$$SourceItemImplCopyWithImpl<$Res>
    extends _$SourceItemCopyWithImpl<$Res, _$SourceItemImpl>
    implements _$$SourceItemImplCopyWith<$Res> {
  __$$SourceItemImplCopyWithImpl(
      _$SourceItemImpl _value, $Res Function(_$SourceItemImpl) _then)
      : super(_value, _then);

  /// Create a copy of SourceItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? baseUrl = null,
    Object? enabled = null,
  }) {
    return _then(_$SourceItemImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      baseUrl: null == baseUrl
          ? _value.baseUrl
          : baseUrl // ignore: cast_nullable_to_non_nullable
              as String,
      enabled: null == enabled
          ? _value.enabled
          : enabled // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SourceItemImpl implements _SourceItem {
  const _$SourceItemImpl(
      {required this.id,
      required this.name,
      @JsonKey(name: 'base_url') required this.baseUrl,
      this.enabled = true});

  factory _$SourceItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$SourceItemImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  @JsonKey(name: 'base_url')
  final String baseUrl;
  @override
  @JsonKey()
  final bool enabled;

  @override
  String toString() {
    return 'SourceItem(id: $id, name: $name, baseUrl: $baseUrl, enabled: $enabled)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SourceItemImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.baseUrl, baseUrl) || other.baseUrl == baseUrl) &&
            (identical(other.enabled, enabled) || other.enabled == enabled));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, baseUrl, enabled);

  /// Create a copy of SourceItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SourceItemImplCopyWith<_$SourceItemImpl> get copyWith =>
      __$$SourceItemImplCopyWithImpl<_$SourceItemImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SourceItemImplToJson(
      this,
    );
  }
}

abstract class _SourceItem implements SourceItem {
  const factory _SourceItem(
      {required final String id,
      required final String name,
      @JsonKey(name: 'base_url') required final String baseUrl,
      final bool enabled}) = _$SourceItemImpl;

  factory _SourceItem.fromJson(Map<String, dynamic> json) =
      _$SourceItemImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  @JsonKey(name: 'base_url')
  String get baseUrl;
  @override
  bool get enabled;

  /// Create a copy of SourceItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SourceItemImplCopyWith<_$SourceItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
