// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_recommendation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AiRecommendationImpl _$$AiRecommendationImplFromJson(
        Map<String, dynamic> json) =>
    _$AiRecommendationImpl(
      id: json['id'] as String? ?? '',
      dailyProteinGram: (json['dailyProteinGram'] as num).toDouble(),
      perIntakeGram: (json['perIntakeGram'] as num?)?.toDouble() ?? 0.0,
      intakeCount: (json['intakeCount'] as num?)?.toInt() ?? 0,
      servingsPerDay: (json['servingsPerDay'] as num?)?.toInt() ?? 0,
      proteinPerServing: (json['proteinPerServing'] as num?)?.toDouble() ?? 0.0,
      tips:
          (json['tips'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
      reasoning: json['reasoning'] as String,
      applied: json['applied'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$AiRecommendationImplToJson(
        _$AiRecommendationImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'dailyProteinGram': instance.dailyProteinGram,
      'perIntakeGram': instance.perIntakeGram,
      'intakeCount': instance.intakeCount,
      'servingsPerDay': instance.servingsPerDay,
      'proteinPerServing': instance.proteinPerServing,
      'tips': instance.tips,
      'reasoning': instance.reasoning,
      'applied': instance.applied,
      'createdAt': instance.createdAt.toIso8601String(),
    };
