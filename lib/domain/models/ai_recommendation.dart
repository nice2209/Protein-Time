import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_recommendation.freezed.dart';
part 'ai_recommendation.g.dart';

@freezed
class AiRecommendation with _$AiRecommendation {
  const factory AiRecommendation({
    required String id,
    required double dailyProteinGram,
    required double perIntakeGram,
    required int intakeCount,
    required String reasoning,
    @Default(false) bool applied,
    required DateTime createdAt,
  }) = _AiRecommendation;

  factory AiRecommendation.fromJson(Map<String, dynamic> json) =>
      _$AiRecommendationFromJson(json);
}
