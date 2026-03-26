import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/home/home_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';

class IntakeSettingsScreen extends ConsumerStatefulWidget {
  const IntakeSettingsScreen({super.key});

  @override
  ConsumerState<IntakeSettingsScreen> createState() =>
      _IntakeSettingsScreenState();
}

class _IntakeSettingsScreenState
    extends ConsumerState<IntakeSettingsScreen> {
  final _targetCtrl = TextEditingController();
  int _dailyCount = 3;
  bool _loaded = false;
  bool _isDirty = false;

  @override
  void initState() {
    super.initState();
    _targetCtrl.addListener(_markDirty);
  }

  void _markDirty() {
    if (_loaded && !_isDirty) {
      setState(() => _isDirty = true);
    }
  }

  @override
  void dispose() {
    _targetCtrl.dispose();
    super.dispose();
  }

  void _loadData(Map<String, dynamic>? userData) {
    if (_loaded || userData == null) return;
    _loaded = true;
    final settings = userData['settings'];
    final profile = userData['profile'];
    final target =
        (settings?['targetProteinGram'] as num?)?.toDouble() ?? 90.0;
    final count =
        (profile?['dailyIntakeCount'] as num?)?.toInt() ?? 3;
    _targetCtrl.removeListener(_markDirty);
    setState(() {
      _targetCtrl.text = target.toStringAsFixed(0);
      _dailyCount = count;
    });
    _targetCtrl.addListener(_markDirty);
  }

  Future<void> _save() async {
    final target = double.tryParse(_targetCtrl.text);
    if (target == null || target <= 0) return;

    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    if (uid == null) return;

    await ref.read(firestoreDataSourceProvider).updateUser(uid, {
      'settings.targetProteinGram': target,
      'profile.dailyIntakeCount': _dailyCount,
      'updatedAt': DateTime.now().toIso8601String(),
    });

    if (!mounted) return;
    setState(() => _isDirty = false);
    SnackBarHelper.showSuccess(context, '저장되었습니다');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userStreamProvider);
    userAsync.whenData(_loadData);
    final theme = Theme.of(context);

    return PopScope(
      canPop: !_isDirty,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final leave = await _confirmDiscard(context);
        if (leave && context.mounted) context.pop();
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text('섭취 설정'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('저장',
                style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 목표 단백질량
            Text('하루 목표 단백질량',
                style: theme.textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSizes.spacingItem),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.paddingCard),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('목표 단백질 (g)',
                        style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _targetCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                              decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'[\d.]'))
                      ],
                      style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 18,
                          fontWeight: FontWeight.w600),
                      decoration: const InputDecoration(
                        suffixText: 'g',
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacingItem),
                    Text('권장량 빠른 선택',
                        style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Row(
                      children: [60, 80, 100, 120].map((g) {
                        final isSelected = _targetCtrl.text == '$g';
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => setState(() { _targetCtrl.text = '$g'; if (_loaded) _isDirty = true; }),
                            borderRadius: BorderRadius.circular(8),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : theme.dividerColor.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${g}g',
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : theme.colorScheme.onSurface
                                          .withOpacity(0.6),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.spacingSection),

            // 하루 섭취 횟수
            Text('하루 섭취 횟수',
                style: theme.textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSizes.spacingItem),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.paddingCard),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Text('섭취 횟수',
                            style: theme.textTheme.titleMedium),
                        Row(
                          children: [
                            IconButton(
                              onPressed: _dailyCount > 1
                                  ? () => setState(() { _dailyCount--; if (_loaded) _isDirty = true; })
                                  : null,
                              icon: const Icon(
                                  Icons.remove_circle_outline),
                              color: AppColors.primary,
                            ),
                            Text(
                              '$_dailyCount회',
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            IconButton(
                              onPressed: _dailyCount < 6
                                  ? () => setState(() { _dailyCount++; if (_loaded) _isDirty = true; })
                                  : null,
                              icon: const Icon(
                                  Icons.add_circle_outline),
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.primary,
                        inactiveTrackColor:
                            theme.dividerColor,
                        thumbColor: AppColors.primary,
                        overlayColor:
                            AppColors.primary.withOpacity(0.15),
                        trackHeight: 4,
                      ),
                      child: Slider(
                        value: _dailyCount.toDouble(),
                        min: 1,
                        max: 6,
                        divisions: 5,
                        onChanged: (v) => setState(() { _dailyCount = v.round(); if (_loaded) _isDirty = true; }),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('1회', style: theme.textTheme.bodySmall),
                        Text('6회', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ), // PopScope
    );
  }

  Future<bool> _confirmDiscard(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('저장 안한 변경사항'),
        content: const Text('변경사항이 저장되지 않았어요.\n나가시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('나가기', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    return result == true;
  }
}
