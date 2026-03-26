import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_recommendation.freezed.dart';
part 'ai_recommendation.g.dart';

@freezed
class AiRecommendation with _$AiRecommendation {
  const factory AiRecommendation({
    @Default('') String id,
    required double dailyProteinGram,
    // Legacy field kept for backwards compatibility
    @Default(0.0) double perIntakeGram,
    @Default(0) int intakeCount,
    // New fields from Firebase AI Logic response
    @Default(0) int servingsPerDay,
    @Default(0.0) double proteinPerServing,
    @Default([]) List<String> tips,
    required String reasoning,
    @Default(false) bool applied,
    required DateTime createdAt,
  }) = _AiRecommendation;

  factory AiRecommendation.fromJson(Map<String, dynamic> json) =>
      _$AiRecommendationFromJson(json);
}
