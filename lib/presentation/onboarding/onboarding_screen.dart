import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/profile/profile_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../routing/app_router.dart';
import '../common/custom_button.dart';
import '../common/custom_text_field.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;
  final int _totalPages = 3;

  final _bodyFormKey = GlobalKey<FormState>();

  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _muscleMassCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();

  String _selectedPurpose = 'muscle_gain';
  int _dailyIntakeCount = 3;

  @override
  void dispose() {
    _pageController.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _muscleMassCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage == 0) {
      if (!_bodyFormKey.currentState!.validate()) return;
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

  Future<void> _onComplete() async {
    await ref.read(profileControllerProvider.notifier).saveOnboarding(
          height: double.parse(_heightCtrl.text),
          weight: double.parse(_weightCtrl.text),
          muscleMass: _muscleMassCtrl.text.isNotEmpty
              ? double.tryParse(_muscleMassCtrl.text)
              : null,
          age: int.parse(_ageCtrl.text),
          purpose: _selectedPurpose,
          dailyIntakeCount: _dailyIntakeCount,
        );

    if (!mounted) return;
    final state = ref.read(profileControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.error.toString()),
          backgroundColor: AppColors.error,
        ),
      );
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(profileControllerProvider).isLoading;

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
            onPressed: () => context.go(AppRoutes.home),
            child: const Text(AppStrings.skip,
                style: TextStyle(color: AppColors.textSecondary)),
          ),
        ],
      ),
      body: Column(
        children: [
          _ProgressIndicator(current: _currentPage, total: _totalPages),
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
                  onSelected: (p) => setState(() => _selectedPurpose = p),
                ),
                _IntakeCountPage(
                  count: _dailyIntakeCount,
                  onChanged: (c) => setState(() => _dailyIntakeCount = c),
                ),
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
    );
  }
}

class _ProgressIndicator extends StatelessWidget {
  final int current;
  final int total;
  const _ProgressIndicator({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.screenPadding, vertical: 12),
      child: Row(
        children: List.generate(total, (i) {
          return Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: i <= current ? AppColors.primary : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }
}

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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('신체 정보',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            const Text('정확한 추천을 위해 입력해주세요',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: heightCtrl,
                    labelText: AppStrings.height,
                    hintText: '170',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
                    ],
                    textInputAction: TextInputAction.next,
                    validator: Validators.height,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    controller: weightCtrl,
                    labelText: AppStrings.weight,
                    hintText: '70',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
                    ],
                    textInputAction: TextInputAction.next,
                    validator: Validators.weight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: muscleMassCtrl,
                    labelText: '${AppStrings.muscleMass} (선택)',
                    hintText: '35',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
                    ],
                    textInputAction: TextInputAction.next,
                    validator: Validators.muscleMass,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    controller: ageCtrl,
                    labelText: AppStrings.age,
                    hintText: '25',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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

class _PurposePage extends StatelessWidget {
  final String selected;
  final void Function(String) onSelected;

  const _PurposePage({required this.selected, required this.onSelected});

  static const purposes = <Map<String, dynamic>>[
    {'key': 'muscle_gain', 'label': '근육 증가', 'icon': Icons.fitness_center, 'desc': '근성장과 벌크업이 목표'},
    {'key': 'diet', 'label': '다이어트', 'icon': Icons.local_fire_department, 'desc': '체지방 감소와 컷팅이 목표'},
    {'key': 'health', 'label': '건강 유지', 'icon': Icons.favorite_outline, 'desc': '전반적인 건강 관리'},
    {'key': 'recovery', 'label': '운동 회복', 'icon': Icons.bolt, 'desc': '운동 후 빠른 회복'},
    {'key': 'etc', 'label': '기타', 'icon': Icons.star_outline, 'desc': '기타 목적'},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('섭취 목적',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          const Text('어떤 목표를 갖고 계신가요?',
              style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          ...purposes.map((p) {
            final isSelected = selected == p['key'];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () => onSelected(p['key']!),
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.15)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary.withOpacity(0.2)
                              : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          p['icon'] as IconData,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p['label']!,
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              p['desc']!,
                              style: const TextStyle(
                                  color: AppColors.textSecondary, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        const Icon(Icons.check_circle,
                            color: AppColors.primary, size: 22),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _IntakeCountPage extends StatelessWidget {
  final int count;
  final void Function(int) onChanged;

  const _IntakeCountPage({required this.count, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('하루 섭취 횟수',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          const Text('하루에 몇 번 프로틴을 드실 건가요?',
              style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 48),
          Center(
            child: Column(
              children: [
                Text(
                  '$count',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 96,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text('회 / 일',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 18)),
              ],
            ),
          ),
          const SizedBox(height: 40),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.surfaceVariant,
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withOpacity(0.2),
              trackHeight: 6,
            ),
            child: Slider(
              value: count.toDouble(),
              min: 1,
              max: 6,
              divisions: 5,
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('1회', style: TextStyle(color: AppColors.textSecondary)),
              Text('6회', style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [1, 2, 3, 4, 5, 6].map((n) {
              final isSelected = count == n;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: InkWell(
                  onTap: () => onChanged(n),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color:
                          isSelected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$n',
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
