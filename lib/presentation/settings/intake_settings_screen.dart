import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/home/home_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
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
    setState(() {
      _targetCtrl.text = target.toStringAsFixed(0);
      _dailyCount = count;
    });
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('저장되었습니다'),
        backgroundColor: AppColors.success,
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userStreamProvider);

    userAsync.whenData(_loadData);

    return Scaffold(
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
            const Text('하루 목표 단백질량',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('목표 단백질 (g)',
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _targetCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'[\d.]'))
                      ],
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        suffixText: 'g',
                        suffixStyle: const TextStyle(
                            color: AppColors.textSecondary),
                        filled: true,
                        fillColor: AppColors.surfaceVariant,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // 권장량 빠른 선택
                    const Text('권장량 빠른 선택',
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12)),
                    const SizedBox(height: 8),
                    Row(
                      children: [60, 80, 100, 120].map((g) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => setState(
                                () => _targetCtrl.text = '$g'),
                            borderRadius:
                                BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color:
                                    _targetCtrl.text == '$g'
                                        ? AppColors.primary
                                        : AppColors.surfaceVariant,
                                borderRadius:
                                    BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${g}g',
                                style: TextStyle(
                                  color: _targetCtrl.text == '$g'
                                      ? Colors.white
                                      : AppColors.textSecondary,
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
            const SizedBox(height: 24),

            // 하루 섭취 횟수
            const Text('하루 섭취 횟수',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('섭취 횟수',
                            style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15)),
                        Row(
                          children: [
                            IconButton(
                              onPressed: _dailyCount > 1
                                  ? () => setState(
                                      () => _dailyCount--)
                                  : null,
                              icon: const Icon(
                                  Icons.remove_circle_outline),
                              color: AppColors.primary,
                            ),
                            Text(
                              '$_dailyCount회',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            IconButton(
                              onPressed: _dailyCount < 6
                                  ? () => setState(
                                      () => _dailyCount++)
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
                        inactiveTrackColor: AppColors.surfaceVariant,
                        thumbColor: AppColors.primary,
                        overlayColor:
                            AppColors.primary.withOpacity(0.2),
                        trackHeight: 4,
                      ),
                      child: Slider(
                        value: _dailyCount.toDouble(),
                        min: 1,
                        max: 6,
                        divisions: 5,
                        onChanged: (v) =>
                            setState(() => _dailyCount = v.round()),
                      ),
                    ),
                    const Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Text('1회',
                            style: TextStyle(
                                color: AppColors.textHint,
                                fontSize: 12)),
                        Text('6회',
                            style: TextStyle(
                                color: AppColors.textHint,
                                fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
