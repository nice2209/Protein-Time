// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'protein_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProteinInfoImpl _$$ProteinInfoImplFromJson(Map<String, dynamic> json) =>
    _$ProteinInfoImpl(
      servingSizeGram: (json['servingSizeGram'] as num?)?.toDouble() ?? 30.0,
      proteinPerServing:
          (json['proteinPerServing'] as num?)?.toDouble() ?? 24.0,
      caloriesPerServing:
          (json['caloriesPerServing'] as num?)?.toDouble() ?? 120.0,
    );

Map<String, dynamic> _$$ProteinInfoImplToJson(_$ProteinInfoImpl instance) =>
    <String, dynamic>{
      'servingSizeGram': instance.servingSizeGram,
      'proteinPerServing': instance.proteinPerServing,
      'caloriesPerServing': instance.caloriesPerServing,
    };
