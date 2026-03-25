// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intake_schedule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$IntakeScheduleImpl _$$IntakeScheduleImplFromJson(Map<String, dynamic> json) =>
    _$IntakeScheduleImpl(
      id: json['id'] as String,
      hour: (json['hour'] as num).toInt(),
      minute: (json['minute'] as num).toInt(),
      enabled: json['enabled'] as bool? ?? true,
      label: json['label'] as String?,
    );

Map<String, dynamic> _$$IntakeScheduleImplToJson(
        _$IntakeScheduleImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'hour': instance.hour,
      'minute': instance.minute,
      'enabled': instance.enabled,
      'label': instance.label,
    };
