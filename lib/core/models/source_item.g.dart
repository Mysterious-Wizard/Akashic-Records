// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'source_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SourceItemImpl _$$SourceItemImplFromJson(Map<String, dynamic> json) =>
    _$SourceItemImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      baseUrl: json['base_url'] as String,
      enabled: json['enabled'] as bool? ?? true,
    );

Map<String, dynamic> _$$SourceItemImplToJson(_$SourceItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'base_url': instance.baseUrl,
      'enabled': instance.enabled,
    };
