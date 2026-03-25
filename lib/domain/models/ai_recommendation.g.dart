// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_recommendation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AiRecommendationImpl _$$AiRecommendationImplFromJson(
        Map<String, dynamic> json) =>
    _$AiRecommendationImpl(
      id: json['id'] as String,
      dailyProteinGram: (json['dailyProteinGram'] as num).toDouble(),
      perIntakeGram: (json['perIntakeGram'] as num).toDouble(),
      intakeCount: (json['intakeCount'] as num).toInt(),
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
      'reasoning': instance.reasoning,
      'applied': instance.applied,
      'createdAt': instance.createdAt.toIso8601String(),
    };
