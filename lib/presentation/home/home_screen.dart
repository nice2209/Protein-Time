import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../../application/home/home_controller.dart';
import '../../application/home/countdown_provider.dart';
import '../../application/intake/intake_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../domain/models/intake_record.dart';
import '../../routing/app_router.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todayGram = ref.watch(todayTotalGramProvider);
    final targetGram = ref.watch(targetProteinGramProvider);
    final achievementRate =
        targetGram > 0 ? (todayGram / targetGram).clamp(0.0, 1.0) : 0.0;
    final displayName = ref.watch(userStreamProvider).maybeWhen(
          data: (d) => d?['displayName'] as String? ?? '',
          orElse: () => '',
        );
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── 상단 헤더 ──────────────────────────────────────────
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.screenPadding,
                      AppSizes.spacingSection,
                      AppSizes.screenPadding,
                      0,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName.isNotEmpty
                                    ? '안녕하세요, $displayName님'
                                    : '안녕하세요',
                                style: theme.textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '오늘도 목표를 향해 달려봐요',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => context.push(AppRoutes.profile),
                          icon: CircleAvatar(
                            radius: 20,
                            backgroundColor:
                                AppColors.primary.withOpacity(0.15),
                            child: Text(
                              displayName.isNotEmpty
                                  ? displayName[0].toUpperCase()
                                  : 'P',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── 본문 콘텐츠 ────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  FadeTransition(
                    opacity: _fade,
                    child: SlideTransition(
                      position: _slide,
                      child: Column(
                        children: [
                          // 대시보드 캐릭터 배너
                          const _HyjBanner(),
                          const SizedBox(height: AppSizes.spacingItem),

                          // 오늘의 섭취 카드
                          _AchievementCard(
                            achievementRate: achievementRate,
                            todayIntakeGram: todayGram,
                            targetGram: targetGram,
                          ),
                          const SizedBox(height: AppSizes.spacingItem),

                          // 다음 섭취까지 카운트다운
                          const _CountdownCard(),
                          const SizedBox(height: AppSizes.spacingSection),

                          // 빠른 섭취 버튼
                          SizedBox(
                            width: double.infinity,
                            height: AppSizes.buttonHeight,
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _showAddIntakeSheet(context, ref),
                              icon: const Icon(Icons.add),
                              label: const Text('섭취 기록하기'),
                            ),
                          ),
                          const SizedBox(height: AppSizes.spacingSection),

                          // 오늘 기록 섹션
                          _SectionHeader(
                            title: '오늘 기록',
                            onTap: () => context.push(AppRoutes.records),
                          ),
                          const SizedBox(height: AppSizes.spacingItem),
                          const _TodayIntakeList(),
                          const SizedBox(height: AppSizes.spacingSection),

                          // 설정 퀵 액션
                          _SectionHeader(title: '설정'),
                          const SizedBox(height: AppSizes.spacingItem),
                          const _QuickActions(),
                          const SizedBox(height: AppSizes.spacingSection),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddIntakeSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddIntakeSheet(ref: ref),
    );
  }
}

// ── 섭취 기록 BottomSheet ─────────────────────────────────

class _AddIntakeSheet extends ConsumerStatefulWidget {
  final WidgetRef ref;
  const _AddIntakeSheet({required this.ref});

  @override
  ConsumerState<_AddIntakeSheet> createState() => _AddIntakeSheetState();
}

class _AddIntakeSheetState extends ConsumerState<_AddIntakeSheet> {
  final _scoopCtrl = TextEditingController(text: '1');

  @override
  void dispose() {
    _scoopCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(intakeControllerProvider).isLoading;
    final userAsync = ref.watch(userStreamProvider);
    final theme = Theme.of(context);

    final rawProteinInfo = userAsync.maybeWhen(
      data: (d) => d?['settings']?['proteinInfo'],
      orElse: () => null,
    );
    final servingSizeGram = rawProteinInfo != null
        ? (rawProteinInfo['servingSizeGram'] as num?)?.toDouble() ?? 30.0
        : null;
    final hasProteinInfo = servingSizeGram != null;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSizes.screenPadding,
        right: AppSizes.screenPadding,
        top: AppSizes.screenPadding,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSizes.screenPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 드래그 핸들
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(
            '섭취 기록 추가',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSizes.spacingItem),
          if (!hasProteinInfo)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: AppColors.warning, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                        context.push(AppRoutes.proteinSettings);
                      },
                      child: const Text(
                        '프로틴 정보를 먼저 설정해주세요 (탭하여 이동)',
                        style: TextStyle(
                            color: AppColors.warning, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              '1스쿱 = ${servingSizeGram.toStringAsFixed(0)} g (저장된 값 기준)',
              style: theme.textTheme.bodySmall,
            ),
          const SizedBox(height: AppSizes.spacingItem),
          TextField(
            controller: _scoopCtrl,
            keyboardType: TextInputType.number,
            style: TextStyle(color: theme.colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: '섭취 스쿱 수',
              suffixText: '스쿱',
            ),
          ),
          const SizedBox(height: AppSizes.spacingSection),
          SizedBox(
            width: double.infinity,
            height: AppSizes.buttonHeight,
            child: ElevatedButton(
              onPressed: isLoading ? null : _submit,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: isLoading
                    ? const SizedBox(
                        key: ValueKey('loading'),
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        key: ValueKey('label'),
                        '기록하기',
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final scoops = int.tryParse(_scoopCtrl.text);
    if (scoops == null || scoops <= 0) return;

    await ref
        .read(intakeControllerProvider.notifier)
        .addManualRecord(scoops: scoops);

    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

// ── 달성률 카드 ───────────────────────────────────────────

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
    final isDone = achievementRate >= 1.0;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: achievementRate.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, animatedPercent, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDone
                  ? [
                      AppColors.success.withOpacity(0.85),
                      AppColors.success.withOpacity(0.55),
                    ]
                  : [
                      AppColors.primary.withOpacity(0.9),
                      AppColors.primary.withOpacity(0.6),
                    ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.paddingCard),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isDone)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      '🎉 오늘 목표 완료!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                Row(
                  children: [
                    // 원형 진행 바
                    CircularPercentIndicator(
                      radius: 56,
                      lineWidth: 9,
                      percent: animatedPercent,
                      center: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(animatedPercent * 100).toStringAsFixed(0)}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      progressColor: Colors.white,
                      backgroundColor: Colors.white.withOpacity(0.25),
                      circularStrokeCap: CircularStrokeCap.round,
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isDone ? '오늘 목표 달성!' : '오늘 달성률',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: todayIntakeGram.toStringAsFixed(0),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      ' / ${targetGram.toStringAsFixed(0)}g',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '목표 ${targetGram.toStringAsFixed(0)}g',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.65),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── 카운트다운 카드 ─────────────────────────────────────────

class _CountdownCard extends ConsumerWidget {
  const _CountdownCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countdownAsync = ref.watch(countdownStreamProvider);
    final nextTime = ref.watch(nextIntakeTimeProvider);
    final profile = ref.watch(userProfileProvider);
    final recordsAsync = ref.watch(todayIntakeRecordsProvider);
    final theme = Theme.of(context);

    final count = profile?.dailyIntakeCount ?? 3;
    final doneCount = recordsAsync.maybeWhen(
      data: (list) => list.length,
      orElse: () => 0,
    );
    final isDone = nextTime == null && doneCount > 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingCard),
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
                        ? AppColors.success.withOpacity(0.12)
                        : AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isDone
                        ? Icons.check_circle_outline
                        : Icons.timer_outlined,
                    color: isDone ? AppColors.success : AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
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
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      if (isDone)
                        Text(
                          '오늘 목표를 완료했습니다',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      else
                        countdownAsync.when(
                          data: (remaining) {
                            if (remaining == null) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '섭취 시간을 설정해주세요',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                  TextButton(
                                    onPressed: () => context
                                        .push(AppRoutes.intakeSettings),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text('설정하러 가기'),
                                  ),
                                ],
                              );
                            }
                            if (remaining == Duration.zero &&
                                nextTime != null) {
                              return const Text(
                                '지금 섭취하세요!',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              );
                            }
                            return AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, animation) =>
                                  FadeTransition(
                                      opacity: animation, child: child),
                              child: Text(
                                _formatDuration(remaining),
                                key: ValueKey(remaining.inSeconds),
                                style: TextStyle(
                                  color: theme.colorScheme.onSurface,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                              ),
                            );
                          },
                          loading: () => const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          ),
                          error: (_, __) => Text(
                            '--:--:--',
                            style: TextStyle(
                              color: theme.colorScheme.onSurface,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spacingItem),
            _IntakeProgress(doneCount: doneCount, totalCount: count),
            if (nextTime != null) ...[
              const SizedBox(height: 8),
              Text(
                '다음 섭취 예정: ${_formatTime(nextTime)}',
                style: theme.textTheme.bodySmall,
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

// ── 섭취 진행 인디케이터 ───────────────────────────────────

class _IntakeProgress extends StatelessWidget {
  final int doneCount;
  final int totalCount;

  const _IntakeProgress(
      {required this.doneCount, required this.totalCount});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: List.generate(totalCount, (i) {
        final done = i < doneCount;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 5,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: done
                  ? AppColors.primary
                  : theme.dividerColor,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        );
      }),
    );
  }
}

// ── 섹션 헤더 ───────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const _SectionHeader({required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium,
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

// ── 오늘 섭취 목록 ────────────────────────────────────────

class _TodayIntakeList extends ConsumerWidget {
  const _TodayIntakeList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsAsync = ref.watch(todayIntakeRecordsProvider);
    final theme = Theme.of(context);

    return recordsAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ),
      ),
      error: (e, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.error_outline,
                  color: AppColors.error, size: 32),
              const SizedBox(height: 8),
              Text('불러오기 실패', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref.invalidate(todayIntakeRecordsProvider),
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      ),
      data: (records) {
        if (records.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.emoji_food_beverage_outlined,
                    color: theme.dividerColor,
                    size: 36,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '아직 오늘 기록이 없어요 💪',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '섭취 기록하기 버튼으로 첫 기록을 남겨보세요!',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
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
                        color: AppColors.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.check,
                          color: AppColors.primary, size: 20),
                    ),
                    title: Text(
                      timeStr,
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      r.source == 'device' ? '디바이스' : '수동 기록',
                      style: theme.textTheme.bodySmall,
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
                          onTap: () =>
                              _confirmDelete(context, ref, r),
                          child: Icon(
                            Icons.close,
                            size: 18,
                            color: theme.colorScheme.onSurface
                                .withOpacity(0.3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < records.length - 1)
                    Divider(height: 1, indent: 16, endIndent: 16),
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
        title: const Text('기록 삭제'),
        content: const Text('이 섭취 기록을 삭제할까요?'),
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

// ── hyj 배너 ─────────────────────────────────────────────

class _HyjBanner extends StatefulWidget {
  const _HyjBanner();

  @override
  State<_HyjBanner> createState() => _HyjBannerState();
}

class _HyjBannerState extends State<_HyjBanner> {
  int _tapCount = 0;

  static const _messages = [
    ('야! 나 보고 있어?! 💪', '열심히 하고 있는 거 알고 있어.\n오늘도 파이팅!'),
    ('어머, 또 탭했어? 🙈', '이러다가 손목 다쳐요!\n프로틴이나 마셔요!'),
    ('3번째야... 진짜로? 🤨', '저 지금 운동 중이거든요.\n방해하지 마세요!'),
    ('아직도? 😅', '이 정도면 팬이네요.\n고마워요, 진심으로!'),
    ('...알겠어, 나 특별해. 🌟', '다들 저만 보잖아요.\n프로틴 드시고 저도 만들어봐요!'),
  ];

  void _onTap() {
    _tapCount++;
    if (_tapCount % 5 == 0) {
      final idx = ((_tapCount ~/ 5) - 1) % _messages.length;
      final msg = _messages[idx];
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(msg.$1),
          content: Text(msg.$2),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ㅋㅋㅋ 알겠어'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      height: 120,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 배경 카드
          Container(
            width: double.infinity,
            height: 110,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        AppColors.primary.withOpacity(0.15),
                        AppColors.primary.withOpacity(0.05),
                      ]
                    : [
                        AppColors.primary.withOpacity(0.08),
                        AppColors.primary.withOpacity(0.02),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppSizes.cardRadius),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.15),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 16, top: 16, bottom: 16, right: 130),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '💪 오늘도 화이팅!',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '꾸준한 섭취가 몸을 만들어요',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurface.withOpacity(0.55),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 캐릭터 이미지 (오른쪽 아래에서 삐죽 나오는 구도)
          Positioned(
            right: -4,
            bottom: -8,
            child: GestureDetector(
              onTap: _onTap,
              child: Transform.rotate(
                angle: 0.05,
                child: Image.asset(
                  'assets/images/hyj.png',
                  width: 115,
                  height: 115,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 퀵 액션 그리드 ────────────────────────────────────────

class _QuickActions extends StatefulWidget {
  const _QuickActions();

  @override
  State<_QuickActions> createState() => _QuickActionsState();
}

class _QuickActionsState extends State<_QuickActions>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  static const _actions = [
    (Icons.auto_awesome, 'AI 추천', AppRoutes.aiResult),
    (Icons.settings_outlined, '섭취 설정', AppRoutes.intakeSettings),
    (Icons.science_outlined, '프로틴 설정', AppRoutes.proteinSettings),
    (Icons.bluetooth_outlined, '디바이스', AppRoutes.device),
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Animation<double> _itemAnim(int i) {
    final start = (i * 0.15).clamp(0.0, 1.0);
    final end = (start + 0.5).clamp(0.0, 1.0);
    return CurvedAnimation(
      parent: _ctrl,
      curve: Interval(start, end, curve: Curves.easeOut),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: AppSizes.spacingItem,
      mainAxisSpacing: AppSizes.spacingItem,
      childAspectRatio: 2.2,
      children: _actions.asMap().entries.map((entry) {
        final i = entry.key;
        final a = entry.value;
        final anim = _itemAnim(i);
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(anim);

        return FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: slide,
            child: InkWell(
              onTap: () => context.push(a.$3),
              borderRadius: BorderRadius.circular(AppSizes.cardRadius),
              child: Container(
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                  border: Border.all(
                    color: theme.dividerColor,
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Icon(a.$1, color: AppColors.primary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        a.$2,
                        style: theme.textTheme.labelLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
