import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/repositories/auth_repository.dart';
import '../../domain/models/ai_recommendation.dart';

part 'ai_controller.g.dart';

/// Gemini API 키는 빌드 시 --dart-define=GEMINI_API_KEY=<key> 로 주입
/// 절대 코드에 직접 넣지 마세요
const _geminiApiKey =
    String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

@riverpod
class AiController extends _$AiController {
  @override
  AsyncValue<AiRecommendation?> build() => const AsyncValue.data(null);

  Future<void> getRecommendation({
    required double height,
    required double weight,
    double? muscleMass,
    required int age,
    required String purpose,
    required int dailyIntakeCount,
  }) async {
    if (_geminiApiKey.isEmpty) {
      state = AsyncValue.error(
        'Gemini API 키가 설정되지 않았습니다. '
        '--dart-define=GEMINI_API_KEY=<key> 로 빌드하세요.',
        StackTrace.current,
      );
      return;
    }

    state = const AsyncValue.loading();
    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash-lite-preview-06-17',
        apiKey: _geminiApiKey,
      );
      final prompt = '''
당신은 운동 영양 전문가입니다. 아래 사용자 정보를 바탕으로 최적의 단백질 보충제 섭취 계획을 추천해주세요.

사용자 정보:
- 키: ${height}cm
- 몸무게: ${weight}kg
- 근육량: ${muscleMass != null ? '${muscleMass}kg' : '정보 없음'}
- 나이: ${age}세
- 섭취 목적: $purpose
- 하루 섭취 횟수: $dailyIntakeCount회

아래 JSON 형식으로만 응답해주세요. 다른 텍스트는 포함하지 마세요:
{
  "dailyProteinGram": 숫자,
  "servingsPerDay": 숫자,
  "proteinPerServing": 숫자,
  "reasoning": "추천 이유 한국어로 2~3문장",
  "tips": ["팁1", "팁2", "팁3"]
}
''';
      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      // JSON 블록 마커 제거 후 파싱
      final jsonStr = text
          .replaceAll(RegExp(r'```json\s*'), '')
          .replaceAll(RegExp(r'```\s*'), '')
          .trim();
      final Map<String, dynamic> data =
          jsonDecode(jsonStr) as Map<String, dynamic>;
      final servingsPerDay = (data['servingsPerDay'] as num).toInt();
      final proteinPerServing =
          (data['proteinPerServing'] as num).toDouble();
      final recommendation = AiRecommendation(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        dailyProteinGram: (data['dailyProteinGram'] as num).toDouble(),
        servingsPerDay: servingsPerDay,
        proteinPerServing: proteinPerServing,
        // perIntakeGram 및 intakeCount 는 새 필드에서 유도 (하위 호환)
        perIntakeGram: proteinPerServing,
        intakeCount: servingsPerDay,
        reasoning: data['reasoning'] as String,
        tips: List<String>.from(data['tips'] as List),
        createdAt: DateTime.now(),
      );
      state = AsyncValue.data(recommendation);
    } catch (e, st) {
      state = AsyncValue.error(
        'AI 추천을 가져오는 데 실패했습니다: $e',
        st,
      );
    }
  }

  Future<void> applyRecommendation(AiRecommendation rec) async {
    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('ai_recommendations')
        .add({
      'dailyProteinGram': rec.dailyProteinGram,
      'servingsPerDay': rec.servingsPerDay,
      'proteinPerServing': rec.proteinPerServing,
      'reasoning': rec.reasoning,
      'tips': rec.tips,
      'createdAt': rec.createdAt.toIso8601String(),
      'appliedAt': FieldValue.serverTimestamp(),
    });
  }
}
