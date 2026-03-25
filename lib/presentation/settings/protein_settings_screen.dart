import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/home/home_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';

class ProteinSettingsScreen extends ConsumerStatefulWidget {
  const ProteinSettingsScreen({super.key});

  @override
  ConsumerState<ProteinSettingsScreen> createState() =>
      _ProteinSettingsScreenState();
}

class _ProteinSettingsScreenState
    extends ConsumerState<ProteinSettingsScreen> {
  final _servingSizeCtrl = TextEditingController(text: '30');
  final _proteinPerServingCtrl = TextEditingController(text: '24');
  final _caloriesPerServingCtrl = TextEditingController(text: '120');
  bool _loaded = false;

  @override
  void dispose() {
    _servingSizeCtrl.dispose();
    _proteinPerServingCtrl.dispose();
    _caloriesPerServingCtrl.dispose();
    super.dispose();
  }

  void _loadData(Map<String, dynamic>? userData) {
    if (_loaded || userData == null) return;
    _loaded = true;
    final info = userData['settings']?['proteinInfo'];
    if (info == null) return;
    setState(() {
      _servingSizeCtrl.text =
          (info['servingSizeGram'] as num?)?.toStringAsFixed(0) ??
              '30';
      _proteinPerServingCtrl.text =
          (info['proteinPerServing'] as num?)?.toStringAsFixed(0) ??
              '24';
      _caloriesPerServingCtrl.text =
          (info['caloriesPerServing'] as num?)?.toStringAsFixed(0) ??
              '120';
    });
  }

  Future<void> _save() async {
    final serving = double.tryParse(_servingSizeCtrl.text);
    final protein = double.tryParse(_proteinPerServingCtrl.text);
    final calories = double.tryParse(_caloriesPerServingCtrl.text);

    if (serving == null || protein == null || calories == null) return;

    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    if (uid == null) return;

    await ref.read(firestoreDataSourceProvider).updateUser(uid, {
      'settings.proteinInfo': {
        'servingSizeGram': serving,
        'proteinPerServing': protein,
        'caloriesPerServing': calories,
      },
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

    final serving = double.tryParse(_servingSizeCtrl.text) ?? 30.0;
    final protein =
        double.tryParse(_proteinPerServingCtrl.text) ?? 24.0;
    final calories =
        double.tryParse(_caloriesPerServingCtrl.text) ?? 120.0;
    final proteinRate =
        serving > 0 ? (protein / serving * 100) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('프로틴 설정'),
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
            const Text('1스쿱 영양 정보',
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
                    _NutritionField(
                      label: '1스쿱 용량',
                      controller: _servingSizeCtrl,
                      suffix: 'g',
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    _NutritionField(
                      label: '단백질 함량',
                      controller: _proteinPerServingCtrl,
                      suffix: 'g',
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    _NutritionField(
                      label: '칼로리',
                      controller: _caloriesPerServingCtrl,
                      suffix: 'kcal',
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 미리보기
            const Text('계산 미리보기',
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
                    _PreviewRow(
                        label: '단백질 비율',
                        value: '${proteinRate.toStringAsFixed(1)}%'),
                    const Divider(
                        height: 20, color: AppColors.surfaceVariant),
                    _PreviewRow(
                        label: '1회 섭취 단백질',
                        value: '${protein.toStringAsFixed(0)}g'),
                    const Divider(
                        height: 20, color: AppColors.surfaceVariant),
                    _PreviewRow(
                        label: '1회 섭취 칼로리',
                        value: '${calories.toStringAsFixed(0)}kcal'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            // 인기 프로틴 프리셋
            const Text('프리셋 빠른 선택',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            ..._presets.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => setState(() {
                      _servingSizeCtrl.text =
                          p['serving']!.toStringAsFixed(0);
                      _proteinPerServingCtrl.text =
                          p['protein']!.toStringAsFixed(0);
                      _caloriesPerServingCtrl.text =
                          p['calories']!.toStringAsFixed(0);
                    }),
                    borderRadius:
                        BorderRadius.circular(AppSizes.cardRadius),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(
                            AppSizes.cardRadius),
                        border: Border.all(
                            color: AppColors.surfaceVariant),
                      ),
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(p['name'] as String,
                              style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w500)),
                          Text(
                              '${p['serving']!.toStringAsFixed(0)}g / ${p['protein']!.toStringAsFixed(0)}g 단백질',
                              style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  static const _presets = <Map<String, dynamic>>[
    {
      'name': 'ON Gold Standard',
      'serving': 30.0,
      'protein': 24.0,
      'calories': 120.0
    },
    {
      'name': 'Dymatize ISO100',
      'serving': 30.0,
      'protein': 25.0,
      'calories': 110.0
    },
    {
      'name': 'MyProtein Impact',
      'serving': 25.0,
      'protein': 21.0,
      'calories': 103.0
    },
  ];
}

class _NutritionField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String suffix;
  final void Function(String)? onChanged;

  const _NutritionField({
    required this.label,
    required this.controller,
    required this.suffix,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 120,
          child: Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14)),
        ),
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
            ],
            onChanged: onChanged,
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              suffixText: suffix,
              suffixStyle: const TextStyle(
                  color: AppColors.textSecondary),
              filled: true,
              fillColor: AppColors.surfaceVariant,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PreviewRow extends StatelessWidget {
  final String label;
  final String value;
  const _PreviewRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 14)),
        Text(value,
            style: const TextStyle(
                color: AppColors.primary,
                fontSize: 15,
                fontWeight: FontWeight.w700)),
      ],
    );
  }
}
