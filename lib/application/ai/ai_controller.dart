import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/models/ai_recommendation.dart';
import '../../domain/models/user_model.dart';

part 'ai_controller.g.dart';

// TODO: 프로덕션에서는 Cloud Functions으로 이동 (API 키 보호)
const _openAiApiKey = String.fromEnvironment('OPENAI_API_KEY', defaultValue: '');

@riverpod
class AiController extends _$AiController {
  @override
  AsyncValue<AiRecommendation?> build() => const AsyncValue.data(null);

  Future<void> getRecommendation({
    required UserProfile profile,
    String apiKey = _openAiApiKey,
  }) async {
    if (apiKey.isEmpty) {
      state = AsyncValue.error(
        'OpenAI API 키가 설정되지 않았습니다',
        StackTrace.current,
      );
      return;
    }

    state = const AsyncValue.loading();

    final purposeMap = {
      'muscle_gain': '근육 증가 (벌크업)',
      'diet': '다이어트 (체지방 감소)',
      'health': '건강 유지',
      'recovery': '운동 회복',
      'etc': '기타',
    };

    final prompt = '''
다음 사용자 정보를 바탕으로 하루 단백질 섭취 계획을 추천해주세요.

사용자 정보:
- 키: ${profile.height.toStringAsFixed(0)}cm
- 몸무게: ${profile.weight.toStringAsFixed(0)}kg
- ${profile.muscleMass != null ? '근육량: ${profile.muscleMass!.toStringAsFixed(0)}kg' : ''}
- 나이: ${profile.age}세
- 목적: ${purposeMap[profile.purpose] ?? profile.purpose}
- 하루 섭취 횟수: ${profile.dailyIntakeCount}회

아래 JSON 형식으로만 응답해주세요 (다른 텍스트 없이):
{
  "dailyProteinGram": <하루 목표 단백질량(g) - 숫자>,
  "perIntakeGram": <1회 섭취량(g) - 숫자>,
  "intakeCount": <하루 섭취 횟수 - 숫자>,
  "reasoning": <추천 이유 한국어로 2-3문장>
}
''';

    try {
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'messages': [
            {
              'role': 'system',
              'content': '당신은 스포츠 영양 전문가입니다. 사용자 정보를 분석하여 최적의 단백질 섭취 계획을 JSON 형식으로만 제공합니다.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'temperature': 0.3,
          'max_tokens': 500,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('API 오류: ${response.statusCode}');
      }

      final body = jsonDecode(utf8.decode(response.bodyBytes));
      final content =
          body['choices'][0]['message']['content'] as String;

      // JSON 파싱 (마크다운 코드블록 제거)
      final cleaned = content
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      final data = jsonDecode(cleaned) as Map<String, dynamic>;

      final recommendation = AiRecommendation(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        dailyProteinGram:
            (data['dailyProteinGram'] as num).toDouble(),
        perIntakeGram: (data['perIntakeGram'] as num).toDouble(),
        intakeCount: (data['intakeCount'] as num).toInt(),
        reasoning: data['reasoning'] as String,
        createdAt: DateTime.now(),
      );

      state = AsyncValue.data(recommendation);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
