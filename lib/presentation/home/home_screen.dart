import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../../application/home/home_controller.dart';
import '../../application/home/countdown_provider.dart';
import '../../application/intake/intake_controller.dart';
import '../../application/ai/ai_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../domain/models/intake_record.dart';
import '../../routing/app_router.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayGram = ref.watch(todayTotalGramProvider);
    final targetGram = ref.watch(targetProteinGramProvider);
    final achievementRate =
        targetGram > 0 ? (todayGram / targetGram).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('프로틴타임'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push(AppRoutes.profile),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AchievementCard(
                achievementRate: achievementRate,
                todayIntakeGram: todayGram,
                targetGram: targetGram,
              ),
              const SizedBox(height: 16),
              const _CountdownCard(),
              const SizedBox(height: 16),
              _SectionHeader(
                title: '오늘 섭취 기록',
                onTap: () => context.push(AppRoutes.records),
              ),
              const SizedBox(height: 8),
              const _TodayIntakeList(),
              const SizedBox(height: 16),
              _SectionHeader(title: '설정'),
              const SizedBox(height: 8),
              const _QuickActions(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddIntakeDialog(context, ref),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('섭취 기록',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _showAddIntakeDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddIntakeSheet(ref: ref),
    );
  }
}

class _AddIntakeSheet extends ConsumerStatefulWidget {
  final WidgetRef ref;
  const _AddIntakeSheet({required this.ref});

  @override
  ConsumerState<_AddIntakeSheet> createState() => _AddIntakeSheetState();
}

class _AddIntakeSheetState extends ConsumerState<_AddIntakeSheet> {
  final _gramCtrl = TextEditingController(text: '30');

  @override
  void dispose() {
    _gramCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(intakeControllerProvider).isLoading;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('섭취 기록 추가',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 16),
          TextField(
            controller: _gramCtrl,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              labelText: '단백질량 (g)',
              labelStyle:
                  const TextStyle(color: AppColors.textSecondary),
              suffixText: 'g',
              filled: true,
              fillColor: AppColors.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('기록하기',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final gram = double.tryParse(_gramCtrl.text);
    if (gram == null || gram <= 0) return;

    await ref.read(intakeControllerProvider.notifier).addManualRecord(
          intakeGram: gram,
          proteinGram: gram,
          calories: gram * 4.0,
        );

    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

class _AchievementCard extends StatelessWidget {
  final double achievementRate;
  final double todayIntakeGram;
  final double targetGram;

  const _AchievementCard({
    required this.achievementRate,
    required this.todayIntakeGram,
    required this.targetGram,
  });

  @override
  Widget build(BuildContext context) {
    final percent = achievementRate.clamp(0.0, 1.0);
    final percentText = '${(percent * 100).toStringAsFixed(0)}%';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.cardPadding),
        child: Row(
          children: [
            CircularPercentIndicator(
              radius: 60,
              lineWidth: 10,
              percent: percent,
              center: Text(
                percentText,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              progressColor: AppColors.primary,
              backgroundColor: AppColors.surfaceVariant,
              circularStrokeCap: CircularStrokeCap.round,
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '오늘 달성률',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              '${todayIntakeGram.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const TextSpan(
                          text: 'g',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '목표 ${targetGram.toStringAsFixed(0)}g',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountdownCard extends ConsumerWidget {
  const _CountdownCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countdownAsync = ref.watch(countdownStreamProvider);
    final nextTime = ref.watch(nextIntakeTimeProvider);
    final profile = ref.watch(userProfileProvider);
    final recordsAsync = ref.watch(todayIntakeRecordsProvider);

    final count = profile?.dailyIntakeCount ?? 3;
    final doneCount = recordsAsync.maybeWhen(
      data: (list) => list.length,
      orElse: () => 0,
    );
    final isDone = nextTime == null && doneCount > 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDone
                        ? AppColors.success.withOpacity(0.15)
                        : AppColors.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isDone
                        ? Icons.check_circle_outline
                        : Icons.timer_outlined,
                    color: isDone ? AppColors.success : AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isDone
                            ? '오늘 목표 달성!'
                            : nextTime == null
                                ? '섭취 기록을 추가해주세요'
                                : '다음 섭취까지',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      if (isDone)
                        const Text(
                          '오늘 목표를 완료했습니다',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      else
                        countdownAsync.when(
                          data: (remaining) {
                            if (remaining == Duration.zero && nextTime != null) {
                              return const Text(
                                '지금 섭취하세요!',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              );
                            }
                            return Text(
                              _formatDuration(remaining),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            );
                          },
                          loading: () => const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary),
                          ),
                          error: (_, __) => const Text('--:--:--',
                              style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 28)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // 섭취 진행 상황
            _IntakeProgress(doneCount: doneCount, totalCount: count),
            if (nextTime != null) ...[
              const SizedBox(height: 8),
              Text(
                '다음 섭취 예정: ${_formatTime(nextTime)}',
                style: const TextStyle(
                    color: AppColors.textHint, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class _IntakeProgress extends StatelessWidget {
  final int doneCount;
  final int totalCount;

  const _IntakeProgress(
      {required this.doneCount, required this.totalCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalCount, (i) {
        final done = i < doneCount;
        return Expanded(
          child: Container(
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: done ? AppColors.primary : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        );
      }),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const _SectionHeader({required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (onTap != null)
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('전체보기',
                style: TextStyle(fontSize: 13)),
          ),
      ],
    );
  }
}

class _TodayIntakeList extends ConsumerWidget {
  const _TodayIntakeList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsAsync = ref.watch(todayIntakeRecordsProvider);

    return recordsAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
              child: CircularProgressIndicator(color: AppColors.primary)),
        ),
      ),
      error: (e, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
              child: Text('오류: $e',
                  style:
                      const TextStyle(color: AppColors.textSecondary))),
        ),
      ),
      data: (records) {
        if (records.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('아직 섭취 기록이 없습니다',
                    style:
                        TextStyle(color: AppColors.textSecondary)),
              ),
            ),
          );
        }

        return Card(
          child: Column(
            children: records.asMap().entries.map((entry) {
              final i = entry.key;
              final r = entry.value;
              final timeStr =
                  '${r.intakeAt.hour.toString().padLeft(2, '0')}:${r.intakeAt.minute.toString().padLeft(2, '0')}';
              return Column(
                children: [
                  ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.check,
                          color: AppColors.primary, size: 20),
                    ),
                    title: Text(
                      timeStr,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      r.source == 'device' ? '디바이스' : '수동 기록',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${r.proteinGram.toStringAsFixed(0)}g',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _confirmDelete(context, ref, r),
                          child: const Icon(Icons.close,
                              size: 18,
                              color: AppColors.textHint),
                        ),
                      ],
                    ),
                  ),
                  if (i < records.length - 1)
                    const Divider(
                        height: 1, indent: 16, endIndent: 16),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _confirmDelete(
      BuildContext context, WidgetRef ref, IntakeRecord record) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('기록 삭제',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('이 섭취 기록을 삭제할까요?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref
                  .read(intakeControllerProvider.notifier)
                  .deleteRecord(record.id);
            },
            child: const Text('삭제',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final actions = [
      {
        'icon': Icons.auto_awesome,
        'label': 'AI 추천',
        'route': AppRoutes.aiResult
      },
      {
        'icon': Icons.settings_outlined,
        'label': '섭취 설정',
        'route': AppRoutes.intakeSettings
      },
      {
        'icon': Icons.science_outlined,
        'label': '프로틴 설정',
        'route': AppRoutes.proteinSettings
      },
      {
        'icon': Icons.bluetooth_outlined,
        'label': '디바이스',
        'route': AppRoutes.device
      },
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: actions.map((a) {
        return InkWell(
          onTap: () => context.push(a['route'] as String),
          borderRadius:
              BorderRadius.circular(AppSizes.cardRadius),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius:
                  BorderRadius.circular(AppSizes.cardRadius),
            ),
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(a['icon'] as IconData,
                    color: AppColors.primary, size: 22),
                const SizedBox(width: 10),
                Text(
                  a['label'] as String,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
