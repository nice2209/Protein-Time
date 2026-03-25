import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/ai/ai_controller.dart';
import '../../application/home/home_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/models/ai_recommendation.dart';
import '../../routing/app_router.dart';

// API 키 입력 provider (세션 내 임시 저장)
final _apiKeyProvider = StateProvider<String>((ref) => '');

class AiResultScreen extends ConsumerStatefulWidget {
  const AiResultScreen({super.key});

  @override
  ConsumerState<AiResultScreen> createState() => _AiResultScreenState();
}

class _AiResultScreenState extends ConsumerState<AiResultScreen> {
  final _apiKeyCtrl = TextEditingController();
  bool _obscureKey = true;

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  Future<void> _getRecommendation() async {
    final profile = ref.read(userProfileProvider);
    if (profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('프로필을 먼저 설정해주세요'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final apiKey = _apiKeyCtrl.text.trim();
    if (apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OpenAI API 키를 입력해주세요'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    await ref.read(aiControllerProvider.notifier).getRecommendation(
          profile: profile,
          apiKey: apiKey,
        );
  }

  Future<void> _applyRecommendation(AiRecommendation rec) async {
    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    if (uid == null) return;

    await ref.read(firestoreDataSourceProvider).updateUser(uid, {
      'settings.targetProteinGram': rec.dailyProteinGram,
      'profile.dailyIntakeCount': rec.intakeCount,
      'updatedAt': DateTime.now().toIso8601String(),
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('AI 추천이 설정에 적용되었습니다'),
        backgroundColor: AppColors.success,
      ),
    );
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final aiState = ref.watch(aiControllerProvider);
    final profile = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI 추천'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.2),
                    AppColors.primary.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                border: Border.all(
                    color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.auto_awesome,
                        color: AppColors.primary, size: 26),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI 맞춤 추천',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '신체 정보를 분석해 최적의 단백질 플랜을 제공합니다',
                          style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 프로필 요약
            if (profile != null) ...[
              const Text('분석할 프로필',
                  style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceAround,
                    children: [
                      _ProfileChip(
                          icon: Icons.height,
                          value:
                              '${profile.height.toStringAsFixed(0)}cm'),
                      _ProfileChip(
                          icon: Icons.monitor_weight_outlined,
                          value:
                              '${profile.weight.toStringAsFixed(0)}kg'),
                      _ProfileChip(
                          icon: Icons.cake_outlined,
                          value: '${profile.age}세'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // API 키 입력
            const Text('OpenAI API 키',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _apiKeyCtrl,
                      obscureText: _obscureKey,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontFamily: 'monospace'),
                      decoration: InputDecoration(
                        hintText: 'sk-...',
                        hintStyle: const TextStyle(
                            color: AppColors.textHint),
                        filled: true,
                        fillColor: AppColors.surfaceVariant,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureKey
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () => setState(
                              () => _obscureKey = !_obscureKey),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Icon(Icons.lock_outline,
                            size: 12, color: AppColors.textHint),
                        SizedBox(width: 4),
                        Text(
                          'API 키는 기기에 저장되지 않습니다',
                          style: TextStyle(
                              color: AppColors.textHint,
                              fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 추천 요청 버튼
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: aiState.isLoading ? null : _getRecommendation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: aiState.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome,
                        color: Colors.white),
                label: Text(
                  aiState.isLoading ? '분석 중...' : 'AI 추천 받기',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 결과
            aiState.when(
              data: (rec) {
                if (rec == null) return const SizedBox.shrink();
                return _RecommendationResult(
                  recommendation: rec,
                  onApply: () => _applyRecommendation(rec),
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    children: [
                      CircularProgressIndicator(
                          color: AppColors.primary),
                      SizedBox(height: 16),
                      Text('AI가 분석 중입니다...',
                          style: TextStyle(
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ),
              error: (e, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppColors.error),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          e.toString().replaceAll('Exception: ', ''),
                          style: const TextStyle(
                              color: AppColors.error,
                              fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileChip extends StatelessWidget {
  final IconData icon;
  final String value;
  const _ProfileChip({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _RecommendationResult extends StatelessWidget {
  final AiRecommendation recommendation;
  final VoidCallback onApply;

  const _RecommendationResult({
    required this.recommendation,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('AI 추천 결과',
            style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _ResultMetric(
                      icon: Icons.local_fire_department,
                      label: '하루 목표',
                      value:
                          '${recommendation.dailyProteinGram.toStringAsFixed(0)}g',
                      color: AppColors.primary,
                    ),
                    Container(
                        width: 1,
                        height: 50,
                        color: AppColors.surfaceVariant),
                    _ResultMetric(
                      icon: Icons.fitness_center,
                      label: '1회 섭취',
                      value:
                          '${recommendation.perIntakeGram.toStringAsFixed(0)}g',
                      color: AppColors.primaryLight,
                    ),
                    Container(
                        width: 1,
                        height: 50,
                        color: AppColors.surfaceVariant),
                    _ResultMetric(
                      icon: Icons.repeat,
                      label: '하루 횟수',
                      value: '${recommendation.intakeCount}회',
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(color: AppColors.surfaceVariant),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.chat_bubble_outline,
                        color: AppColors.primary, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        recommendation.reasoning,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: onApply,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.check_circle_outline,
                color: Colors.white),
            label: const Text('이 플랜 적용하기',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _ResultMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _ResultMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }
}
