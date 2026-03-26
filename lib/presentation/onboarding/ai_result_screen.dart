import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/ai/ai_controller.dart';
import '../../application/home/home_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../domain/models/ai_recommendation.dart';
import '../../routing/app_router.dart';

class AiResultScreen extends ConsumerWidget {
  const AiResultScreen({super.key});

  Future<void> _getRecommendation(
      BuildContext context, WidgetRef ref) async {
    final profile = ref.read(userProfileProvider);
    if (profile == null) {
      SnackBarHelper.showError(context, '프로필을 먼저 설정해주세요');
      return;
    }

    await ref.read(aiControllerProvider.notifier).getRecommendation(
          height: profile.height,
          weight: profile.weight,
          muscleMass: profile.muscleMass,
          age: profile.age,
          purpose: profile.purpose,
          dailyIntakeCount: profile.dailyIntakeCount,
        );
  }

  Future<void> _applyRecommendation(
      BuildContext context, WidgetRef ref, AiRecommendation rec) async {
    await ref.read(aiControllerProvider.notifier).applyRecommendation(rec);

    if (!context.mounted) return;
    SnackBarHelper.showSuccess(context, 'AI 추천이 기록에 저장되었습니다');
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiState = ref.watch(aiControllerProvider);
    final profile = ref.watch(userProfileProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI 추천'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: () => context.go(AppRoutes.home),
            child: Text(
              '건너뛰기',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더 카드
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingCard),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.15),
                    AppColors.primary.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                border: Border.all(
                    color: AppColors.primary.withOpacity(0.25)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.auto_awesome,
                        color: AppColors.primary, size: 26),
                  ),
                  const SizedBox(width: AppSizes.spacingItem),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AI 맞춤 추천',
                            style: theme.textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          '신체 정보를 분석해 최적의 단백질 플랜을 제공합니다',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.spacingSection),

            // 프로필 요약
            if (profile != null) ...[
              Text('분석할 프로필', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: AppSizes.spacingItem),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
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
              const SizedBox(height: AppSizes.spacingSection),
            ],

            // 로딩 중 진행바
            if (aiState.isLoading) ...[
              Text('AI가 분석 중입니다...', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  backgroundColor: theme.dividerColor,
                  color: AppColors.primary,
                  minHeight: 4,
                ),
              ),
              const SizedBox(height: AppSizes.spacingSection),
            ],

            // 추천 요청 버튼
            SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight,
              child: ElevatedButton.icon(
                onPressed: aiState.isLoading
                    ? null
                    : () => _getRecommendation(context, ref),
                icon: const Icon(Icons.auto_awesome),
                label: Text(aiState.isLoading ? '분석 중...' : 'AI 추천 받기'),
              ),
            ),
            const SizedBox(height: AppSizes.spacingSection),

            // 결과
            aiState.when(
              data: (rec) {
                if (rec == null) return const SizedBox.shrink();
                return _RecommendationResult(
                  recommendation: rec,
                  onApply: () =>
                      _applyRecommendation(context, ref, rec),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (e, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingCard),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppColors.error),
                      const SizedBox(width: AppSizes.spacingItem),
                      Expanded(
                        child: Text(
                          e.toString().replaceAll('Exception: ', ''),
                          style: const TextStyle(
                              color: AppColors.error, fontSize: 13),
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
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 4),
        Text(value,
            style: theme.textTheme.titleMedium),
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
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('AI 추천 결과',
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: AppSizes.spacingItem),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.paddingCard),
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
                        color: theme.dividerColor),
                    _ResultMetric(
                      icon: Icons.fitness_center,
                      label: '1회 단백질',
                      value:
                          '${recommendation.proteinPerServing.toStringAsFixed(0)}g',
                      color: AppColors.primaryLight,
                    ),
                    Container(
                        width: 1,
                        height: 50,
                        color: theme.dividerColor),
                    _ResultMetric(
                      icon: Icons.repeat,
                      label: '하루 횟수',
                      value: '${recommendation.servingsPerDay}회',
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.spacingSection),
                Divider(color: theme.dividerColor),
                const SizedBox(height: AppSizes.spacingItem),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.chat_bubble_outline,
                        color: AppColors.primary, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        recommendation.reasoning,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(height: 1.6),
                      ),
                    ),
                  ],
                ),
                if (recommendation.tips.isNotEmpty) ...[
                  const SizedBox(height: AppSizes.spacingItem),
                  Divider(color: theme.dividerColor),
                  const SizedBox(height: AppSizes.spacingItem),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('추천 팁',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 8),
                  ...recommendation.tips.map((tip) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle,
                                color: AppColors.success, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                tip,
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(height: 1.5),
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSizes.spacingItem),
        SizedBox(
          width: double.infinity,
          height: AppSizes.buttonHeight,
          child: ElevatedButton.icon(
            onPressed: onApply,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('이 플랜 적용하기'),
          ),
        ),
        const SizedBox(height: AppSizes.spacingSection),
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
    final theme = Theme.of(context);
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
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
