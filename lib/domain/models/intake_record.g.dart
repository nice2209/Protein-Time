// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intake_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$IntakeRecordImpl _$$IntakeRecordImplFromJson(Map<String, dynamic> json) =>
    _$IntakeRecordImpl(
      id: json['id'] as String,
      intakeGram: (json['intakeGram'] as num).toDouble(),
      proteinGram: (json['proteinGram'] as num).toDouble(),
      calories: (json['calories'] as num).toDouble(),
      intakeAt: DateTime.parse(json['intakeAt'] as String),
      source: json['source'] as String? ?? 'manual',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$IntakeRecordImplToJson(_$IntakeRecordImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'intakeGram': instance.intakeGram,
      'proteinGram': instance.proteinGram,
      'calories': instance.calories,
      'intakeAt': instance.intakeAt.toIso8601String(),
      'source': instance.source,
      'createdAt': instance.createdAt.toIso8601String(),
    };
