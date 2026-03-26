import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/profile/profile_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../domain/models/intake_schedule.dart';
import '../../domain/models/protein_info.dart';
import '../../routing/app_router.dart';
import '../common/custom_button.dart';
import '../common/custom_text_field.dart';
import '../common/loading_overlay.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;
  final int _totalPages = 5;

  // Step 0: 신체 정보
  final _bodyFormKey = GlobalKey<FormState>();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _muscleMassCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();

  // Step 1: 섭취 목적 + 하루 섭취 횟수
  String _selectedPurpose = 'muscle_gain';
  int _dailyIntakeCount = 3;

  // Step 2: 프로틴 정보
  final _proteinFormKey = GlobalKey<FormState>();
  final _servingSizeCtrl = TextEditingController(text: '30');
  final _proteinPerServingCtrl = TextEditingController(text: '24');
  final _caloriesPerServingCtrl = TextEditingController(text: '120');
  final _dispenseAmountCtrl = TextEditingController(text: '30');

  // Step 3: 섭취 시간 목록
  final List<IntakeSchedule> _intakeSchedules = [];

  @override
  void dispose() {
    _pageController.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _muscleMassCtrl.dispose();
    _ageCtrl.dispose();
    _servingSizeCtrl.dispose();
    _proteinPerServingCtrl.dispose();
    _caloriesPerServingCtrl.dispose();
    _dispenseAmountCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSkip() async {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      return;
    }
    await _saveAndGoHome();
  }

  Future<void> _saveAndGoHome() async {
    final proteinInfo = ProteinInfo(
      servingSizeGram: double.tryParse(_servingSizeCtrl.text) ?? 30.0,
      proteinPerServing:
          double.tryParse(_proteinPerServingCtrl.text) ?? 24.0,
      caloriesPerServing:
          double.tryParse(_caloriesPerServingCtrl.text) ?? 120.0,
    );
    final dispenseAmount =
        double.tryParse(_dispenseAmountCtrl.text) ?? 30.0;
    final height = double.tryParse(_heightCtrl.text) ?? 170.0;
    final weight = double.tryParse(_weightCtrl.text) ?? 70.0;
    final muscleMass = _muscleMassCtrl.text.isNotEmpty
        ? double.tryParse(_muscleMassCtrl.text)
        : null;
    final age = int.tryParse(_ageCtrl.text) ?? 25;

    await ref.read(profileControllerProvider.notifier).saveOnboarding(
          height: height,
          weight: weight,
          muscleMass: muscleMass,
          age: age,
          purpose: _selectedPurpose,
          dailyIntakeCount: _dailyIntakeCount,
          proteinInfo: proteinInfo,
          dispenseAmountGram: dispenseAmount,
          intakeSchedules: _intakeSchedules,
        );

    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  void _nextPage() {
    if (_currentPage == 0) {
      if (!_bodyFormKey.currentState!.validate()) return;
    }
    if (_currentPage == 2) {
      if (!_proteinFormKey.currentState!.validate()) return;
    }
    if (_currentPage == 3) {
      if (_intakeSchedules.isEmpty) {
        SnackBarHelper.showError(context, '섭취 시간을 1개 이상 추가해주세요');
        return;
      }
    }
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _onComplete();
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _addScheduleTime() async {
    final maxCount = _dailyIntakeCount;
    if (_intakeSchedules.length >= maxCount) {
      SnackBarHelper.showWarning(context, '최대 $maxCount개까지 추가할 수 있습니다');
      return;
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked == null) return;
    final id =
        '${picked.hour}_${picked.minute}_${DateTime.now().millisecondsSinceEpoch}';
    setState(() {
      _intakeSchedules.add(IntakeSchedule(
        id: id,
        hour: picked.hour,
        minute: picked.minute,
        enabled: true,
      ));
      _intakeSchedules.sort((a, b) {
        final aMin = a.hour * 60 + a.minute;
        final bMin = b.hour * 60 + b.minute;
        return aMin.compareTo(bMin);
      });
    });
  }

  void _removeSchedule(String id) {
    setState(() {
      _intakeSchedules.removeWhere((s) => s.id == id);
    });
  }

  Future<void> _onComplete() async {
    final proteinInfo = ProteinInfo(
      servingSizeGram: double.tryParse(_servingSizeCtrl.text) ?? 30.0,
      proteinPerServing:
          double.tryParse(_proteinPerServingCtrl.text) ?? 24.0,
      caloriesPerServing:
          double.tryParse(_caloriesPerServingCtrl.text) ?? 120.0,
    );
    final dispenseAmount =
        double.tryParse(_dispenseAmountCtrl.text) ?? 30.0;

    await ref.read(profileControllerProvider.notifier).saveOnboarding(
          height: double.parse(_heightCtrl.text),
          weight: double.parse(_weightCtrl.text),
          muscleMass: _muscleMassCtrl.text.isNotEmpty
              ? double.tryParse(_muscleMassCtrl.text)
              : null,
          age: int.parse(_ageCtrl.text),
          purpose: _selectedPurpose,
          dailyIntakeCount: _dailyIntakeCount,
          proteinInfo: proteinInfo,
          dispenseAmountGram: dispenseAmount,
          intakeSchedules: _intakeSchedules,
        );

    if (!mounted) return;
    final state = ref.read(profileControllerProvider);
    if (state.hasError) {
      SnackBarHelper.showError(context, state.error.toString());
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(profileControllerProvider).isLoading;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.onboardingTitle),
        leading: _currentPage > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: _prevPage,
              )
            : null,
        actions: [
          TextButton(
            onPressed: _onSkip,
            child: Text(
              AppStrings.skip,
              style: TextStyle(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: isLoading,
        child: Column(
          children: [
            // 도트 인디케이터
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.screenPadding,
                vertical: 12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_totalPages, (i) {
                  final isActive = i == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isActive ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primary : theme.dividerColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _BodyInfoPage(
                    formKey: _bodyFormKey,
                    heightCtrl: _heightCtrl,
                    weightCtrl: _weightCtrl,
                    muscleMassCtrl: _muscleMassCtrl,
                    ageCtrl: _ageCtrl,
                  ),
                  _PurposePage(
                    selected: _selectedPurpose,
                    onSelected: (p) =>
                        setState(() => _selectedPurpose = p),
                    dailyIntakeCount: _dailyIntakeCount,
                    onCountChanged: (c) =>
                        setState(() => _dailyIntakeCount = c),
                  ),
                  _ProteinInfoPage(
                    formKey: _proteinFormKey,
                    servingSizeCtrl: _servingSizeCtrl,
                    proteinPerServingCtrl: _proteinPerServingCtrl,
                    caloriesPerServingCtrl: _caloriesPerServingCtrl,
                    dispenseAmountCtrl: _dispenseAmountCtrl,
                  ),
                  _SchedulePage(
                    schedules: _intakeSchedules,
                    dailyIntakeCount: _dailyIntakeCount,
                    onAdd: _addScheduleTime,
                    onRemove: _removeSchedule,
                    onToggle: (id, enabled) {
                      setState(() {
                        final idx = _intakeSchedules
                            .indexWhere((s) => s.id == id);
                        if (idx >= 0) {
                          _intakeSchedules[idx] =
                              _intakeSchedules[idx]
                                  .copyWith(enabled: enabled);
                        }
                      });
                    },
                  ),
                  const _CompletionPage(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSizes.screenPadding, 0, AppSizes.screenPadding, 32),
              child: CustomButton(
                label: _currentPage == _totalPages - 1
                    ? AppStrings.done
                    : AppStrings.next,
                onPressed: _nextPage,
                isLoading: isLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Step 0: 신체 정보 ──────────────────────────────────────

class _BodyInfoPage extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController heightCtrl;
  final TextEditingController weightCtrl;
  final TextEditingController muscleMassCtrl;
  final TextEditingController ageCtrl;

  const _BodyInfoPage({
    required this.formKey,
    required this.heightCtrl,
    required this.weightCtrl,
    required this.muscleMassCtrl,
    required this.ageCtrl,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('신체 정보', style: theme.textTheme.headlineLarge),
            const SizedBox(height: 8),
            Text('정확한 추천을 위해 입력해주세요',
                style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSizes.spacingSection),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: heightCtrl,
                    labelText: AppStrings.height,
                    hintText: '170',
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
                    ],
                    textInputAction: TextInputAction.next,
                    validator: Validators.height,
                  ),
                ),
                const SizedBox(width: AppSizes.spacingItem),
                Expanded(
                  child: CustomTextField(
                    controller: weightCtrl,
                    labelText: AppStrings.weight,
                    hintText: '70',
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
                    ],
                    textInputAction: TextInputAction.next,
                    validator: Validators.weight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spacingItem),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: muscleMassCtrl,
                    labelText: '${AppStrings.muscleMass} (선택)',
                    hintText: '35',
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
                    ],
                    textInputAction: TextInputAction.next,
                    validator: Validators.muscleMass,
                  ),
                ),
                const SizedBox(width: AppSizes.spacingItem),
                Expanded(
                  child: CustomTextField(
                    controller: ageCtrl,
                    labelText: AppStrings.age,
                    hintText: '25',
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly
                    ],
                    textInputAction: TextInputAction.done,
                    validator: Validators.age,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Step 1: 섭취 목적 + 하루 섭취 횟수 ────────────────────

class _PurposePage extends StatelessWidget {
  final String selected;
  final void Function(String) onSelected;
  final int dailyIntakeCount;
  final void Function(int) onCountChanged;

  const _PurposePage({
    required this.selected,
    required this.onSelected,
    required this.dailyIntakeCount,
    required this.onCountChanged,
  });

  static const purposes = <Map<String, dynamic>>[
    {
      'key': 'muscle_gain',
      'label': '근육 증가',
      'icon': Icons.fitness_center,
      'desc': '근성장과 벌크업이 목표'
    },
    {
      'key': 'diet',
      'label': '다이어트',
      'icon': Icons.local_fire_department,
      'desc': '체지방 감소와 컷팅이 목표'
    },
    {
      'key': 'health',
      'label': '건강 유지',
      'icon': Icons.favorite_outline,
      'desc': '전반적인 건강 관리'
    },
    {
      'key': 'recovery',
      'label': '운동 회복',
      'icon': Icons.bolt,
      'desc': '운동 후 빠른 회복'
    },
    {
      'key': 'etc',
      'label': '기타',
      'icon': Icons.star_outline,
      'desc': '기타 목적'
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('섭취 목적', style: theme.textTheme.headlineLarge),
          const SizedBox(height: 8),
          Text('어떤 목표를 갖고 계신가요?',
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSizes.spacingSection),
          ...purposes.map((p) {
            final isSelected = selected == p['key'];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.spacingItem),
              child: InkWell(
                onTap: () => onSelected(p['key']!),
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.10)
                        : theme.cardTheme.color,
                    borderRadius:
                        BorderRadius.circular(AppSizes.cardRadius),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : theme.dividerColor,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary.withOpacity(0.15)
                              : theme.dividerColor.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          p['icon'] as IconData,
                          color: isSelected
                              ? AppColors.primary
                              : theme.colorScheme.onSurface
                                  .withOpacity(0.5),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p['label']!,
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.primary
                                    : theme.colorScheme.onSurface,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              p['desc']!,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        const Icon(Icons.check_circle,
                            color: AppColors.primary, size: 20),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: AppSizes.spacingSection),
          Text('하루 섭취 횟수', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('하루에 몇 번 프로틴을 드실 건가요?',
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSizes.spacingSection),
          Center(
            child: Column(
              children: [
                Text(
                  '$dailyIntakeCount',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 72,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text('회 / 일', style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.spacingSection),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: theme.dividerColor,
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withOpacity(0.15),
              trackHeight: 6,
            ),
            child: Slider(
              value: dailyIntakeCount.toDouble(),
              min: 1,
              max: 6,
              divisions: 5,
              onChanged: (v) => onCountChanged(v.round()),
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
    );
  }
}

// ── Step 2: 프로틴 정보 ────────────────────────────────────

class _ProteinInfoPage extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController servingSizeCtrl;
  final TextEditingController proteinPerServingCtrl;
  final TextEditingController caloriesPerServingCtrl;
  final TextEditingController dispenseAmountCtrl;

  const _ProteinInfoPage({
    required this.formKey,
    required this.servingSizeCtrl,
    required this.proteinPerServingCtrl,
    required this.caloriesPerServingCtrl,
    required this.dispenseAmountCtrl,
  });

  String? _validatePositiveNumber(String? v) {
    if (v == null || v.isEmpty) return '값을 입력해주세요';
    final n = double.tryParse(v);
    if (n == null || n <= 0) return '0보다 큰 숫자를 입력해주세요';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('프로틴 정보', style: theme.textTheme.headlineLarge),
            const SizedBox(height: 8),
            Text('사용 중인 프로틴 제품 정보를 입력해주세요',
                style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSizes.spacingSection),
            Text('영양 정보',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                )),
            const SizedBox(height: AppSizes.spacingItem),
            CustomTextField(
              controller: servingSizeCtrl,
              labelText: '1스쿱 용량 (g)',
              hintText: '30',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
              ],
              textInputAction: TextInputAction.next,
              validator: _validatePositiveNumber,
            ),
            const SizedBox(height: AppSizes.spacingItem),
            CustomTextField(
              controller: proteinPerServingCtrl,
              labelText: '1스쿱당 단백질 (g)',
              hintText: '24',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
              ],
              textInputAction: TextInputAction.next,
              validator: _validatePositiveNumber,
            ),
            const SizedBox(height: AppSizes.spacingItem),
            CustomTextField(
              controller: caloriesPerServingCtrl,
              labelText: '1스쿱당 칼로리 (kcal)',
              hintText: '120',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
              ],
              textInputAction: TextInputAction.next,
              validator: _validatePositiveNumber,
            ),
            const SizedBox(height: AppSizes.spacingSection),
            Text('배출량 설정',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                )),
            const SizedBox(height: AppSizes.spacingItem),
            CustomTextField(
              controller: dispenseAmountCtrl,
              labelText: '1회 배출량 (g)',
              hintText: '30',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
              ],
              textInputAction: TextInputAction.done,
              validator: _validatePositiveNumber,
            ),
            const SizedBox(height: 8),
            Text(
              '디바이스가 1회에 배출할 프로틴 양입니다.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Step 3: 섭취 시간 설정 ─────────────────────────────────

class _SchedulePage extends StatelessWidget {
  final List<IntakeSchedule> schedules;
  final int dailyIntakeCount;
  final VoidCallback onAdd;
  final void Function(String id) onRemove;
  final void Function(String id, bool enabled) onToggle;

  const _SchedulePage({
    required this.schedules,
    required this.dailyIntakeCount,
    required this.onAdd,
    required this.onRemove,
    required this.onToggle,
  });

  String _formatTime(int hour, int minute) {
    final period = hour < 12 ? '오전' : '오후';
    final displayHour = hour == 0
        ? 12
        : hour > 12
            ? hour - 12
            : hour;
    return '$period $displayHour:${minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('섭취 시간 설정', style: theme.textTheme.headlineLarge),
          const SizedBox(height: 8),
          Text(
            '하루 $dailyIntakeCount회 섭취 시간을 설정해주세요 (최소 1개)',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSizes.spacingSection),
          if (schedules.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Column(
                children: [
                  Icon(Icons.alarm_add,
                      color: theme.colorScheme.onSurface.withOpacity(0.25),
                      size: 40),
                  const SizedBox(height: 12),
                  Text(
                    '아래 버튼을 눌러 섭취 시간을 추가하세요',
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            Card(
              child: Column(
                children: schedules.asMap().entries.map((entry) {
                  final schedule = entry.value;
                  return Column(
                    children: [
                      ListTile(
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: schedule.enabled
                                ? AppColors.primary.withOpacity(0.12)
                                : theme.dividerColor.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.alarm,
                            color: schedule.enabled
                                ? AppColors.primary
                                : theme.colorScheme.onSurface
                                    .withOpacity(0.3),
                            size: 18,
                          ),
                        ),
                        title: Text(
                          _formatTime(schedule.hour, schedule.minute),
                          style: TextStyle(
                            color: schedule.enabled
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurface
                                    .withOpacity(0.4),
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: schedule.enabled,
                              onChanged: (v) =>
                                  onToggle(schedule.id, v),
                              activeColor: AppColors.primary,
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.error,
                                size: 20,
                              ),
                              onPressed: () =>
                                  onRemove(schedule.id),
                            ),
                          ],
                        ),
                      ),
                      if (entry.key < schedules.length - 1)
                        Divider(height: 1, indent: 16, endIndent: 16),
                    ],
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: AppSizes.spacingItem),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: schedules.length < dailyIntakeCount ? onAdd : null,
              icon: Icon(
                Icons.add_alarm,
                color: schedules.length < dailyIntakeCount
                    ? AppColors.primary
                    : theme.colorScheme.onSurface.withOpacity(0.3),
              ),
              label: Text(
                '시간 추가 (${schedules.length} / $dailyIntakeCount)',
                style: TextStyle(
                  color: schedules.length < dailyIntakeCount
                      ? AppColors.primary
                      : theme.colorScheme.onSurface.withOpacity(0.3),
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(
                  color: schedules.length < dailyIntakeCount
                      ? AppColors.primary
                      : theme.dividerColor,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppSizes.buttonRadius),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spacingItem),
          Text(
            '설정한 시간에 프로틴 섭취 알림이 발송됩니다.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

// ── Step 4: 완료 페이지 ────────────────────────────────────

class _CompletionPage extends StatefulWidget {
  const _CompletionPage();

  @override
  State<_CompletionPage> createState() => _CompletionPageState();
}

class _CompletionPageState extends State<_CompletionPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('설정 완료', style: theme.textTheme.headlineLarge),
          const SizedBox(height: 8),
          Text(
            '모든 정보가 입력되었습니다.\n완료를 누르면 홈으로 이동합니다.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 48),
          Center(
            child: ScaleTransition(
              scale: _scale,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_outline,
                    color: AppColors.success, size: 56),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spacingSection),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingCard),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Text('AI 추천',
                          style: theme.textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '홈 화면에서 AI 추천 메뉴를 통해 맞춤 단백질 섭취 계획을 받아보세요.',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
