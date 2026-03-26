import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/home/home_controller.dart';
import '../../application/profile/profile_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/utils/error_handler.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routing/app_router.dart';
import '../common/loading_overlay.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isEditing = false;
  bool _isSaving = false;

  final _displayNameCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  String _purpose = 'muscle_gain';

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  void _enterEdit(Map<String, dynamic>? userData) {
    final profile = userData?['profile'];
    final displayName = userData?['displayName'] as String? ?? '';
    _displayNameCtrl.text = displayName;
    _heightCtrl.text =
        (profile?['height'] as num?)?.toStringAsFixed(0) ?? '';
    _weightCtrl.text =
        (profile?['weight'] as num?)?.toStringAsFixed(0) ?? '';
    _ageCtrl.text = (profile?['age'] as num?)?.toString() ?? '';
    _purpose = profile?['purpose'] as String? ?? 'muscle_gain';
    setState(() => _isEditing = true);
  }

  void _cancelEdit() {
    setState(() => _isEditing = false);
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    final height = double.tryParse(_heightCtrl.text);
    final weight = double.tryParse(_weightCtrl.text);
    final age = int.tryParse(_ageCtrl.text);
    if (height == null || weight == null || age == null) {
      SnackBarHelper.showError(context, '입력값을 확인해주세요');
      return;
    }
    setState(() => _isSaving = true);
    try {
      await ref.read(profileControllerProvider.notifier).updateProfile(
            displayName: _displayNameCtrl.text.trim(),
            height: height,
            weight: weight,
            age: age,
            purpose: _purpose,
          );
      if (!mounted) return;
      SnackBarHelper.showSuccess(context, '프로필이 저장되었습니다');
      setState(() {
        _isEditing = false;
        _isSaving = false;
      });
    } catch (e) {
      if (!mounted) return;
      SnackBarHelper.showError(context, ErrorHandler.getMessage(e));
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userStreamProvider);
    final profile = ref.watch(userProfileProvider);
    final authUser = ref.watch(authRepositoryProvider).currentUser;
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    final displayName = userAsync.maybeWhen(
      data: (d) => d?['displayName'] as String? ?? '',
      orElse: () => '',
    );

    return PopScope(
      canPop: !_isEditing,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldPop = await _confirmDiscard(context);
        if (shouldPop && context.mounted) context.pop();
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text('프로필'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit, color: AppColors.primary),
              onPressed: () => userAsync.whenData(_enterEdit),
            )
          else
            TextButton(
              onPressed: _cancelEdit,
              child: Text(
                '취소',
                style: TextStyle(
                    color: theme.colorScheme.onSurface.withOpacity(0.5)),
              ),
            ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _isSaving,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 프로필 헤더
              _ProfileHeader(
                displayName: displayName,
                email: authUser?.email ?? '',
              ),
              const SizedBox(height: AppSizes.spacingSection),

              if (!_isEditing) ...[
                // 조회 모드
                if (profile != null) ...[
                  _SectionLabel(title: '신체 정보'),
                  const SizedBox(height: AppSizes.spacingItem),
                  _InfoCard(items: [
                    _InfoItem(
                        label: '키',
                        value:
                            '${profile.height.toStringAsFixed(0)} cm'),
                    _InfoItem(
                        label: '몸무게',
                        value:
                            '${profile.weight.toStringAsFixed(0)} kg'),
                    if (profile.muscleMass != null)
                      _InfoItem(
                          label: '근육량',
                          value:
                              '${profile.muscleMass!.toStringAsFixed(0)} kg'),
                    _InfoItem(label: '나이', value: '${profile.age}세'),
                  ]),
                  const SizedBox(height: AppSizes.spacingItem),
                  _SectionLabel(title: '섭취 목적'),
                  const SizedBox(height: AppSizes.spacingItem),
                  _InfoCard(items: [
                    _InfoItem(
                        label: '목적',
                        value: _purposeLabel(profile.purpose)),
                    _InfoItem(
                        label: '하루 섭취 횟수',
                        value: '${profile.dailyIntakeCount}회'),
                  ]),
                  const SizedBox(height: AppSizes.spacingSection),
                ],

                // 설정 메뉴
                _SectionLabel(title: '설정'),
                const SizedBox(height: AppSizes.spacingItem),

                // 다크모드 토글 카드
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        Icon(
                          isDark ? Icons.dark_mode : Icons.light_mode,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isDark ? '다크 모드' : '라이트 모드',
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                        Switch(
                          value: isDark,
                          onChanged: (v) => ref
                              .read(themeModeProvider.notifier)
                              .toggleTheme(v),
                          activeColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.spacingItem),

                _MenuCard(items: [
                  _MenuItem(
                    icon: Icons.settings_outlined,
                    label: '섭취 설정',
                    onTap: () =>
                        context.push(AppRoutes.intakeSettings),
                  ),
                  _MenuItem(
                    icon: Icons.science_outlined,
                    label: '프로틴 설정',
                    onTap: () =>
                        context.push(AppRoutes.proteinSettings),
                  ),
                  _MenuItem(
                    icon: Icons.notifications_outlined,
                    label: '알림 설정',
                    onTap: () =>
                        context.push(AppRoutes.notificationSettings),
                  ),
                ]),
                const SizedBox(height: AppSizes.spacingItem),
                _MenuCard(items: [
                  _MenuItem(
                    icon: Icons.person_outline,
                    label: '계정 관리',
                    onTap: () => context.push(AppRoutes.account),
                  ),
                  _MenuItem(
                    icon: Icons.logout,
                    label: '로그아웃',
                    onTap: () => _confirmSignOut(context, ref),
                    color: AppColors.error,
                  ),
                ]),
                const SizedBox(height: AppSizes.spacingSection),
              ] else ...[
                // 편집 모드
                _SectionLabel(title: '기본 정보'),
                const SizedBox(height: AppSizes.spacingItem),
                _buildTextField(context, _displayNameCtrl, '이름'),
                const SizedBox(height: AppSizes.spacingSection),
                _SectionLabel(title: '신체 정보'),
                const SizedBox(height: AppSizes.spacingItem),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        context,
                        _heightCtrl,
                        '키 (cm)',
                        keyboardType:
                            const TextInputType.numberWithOptions(
                                decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'[\d.]'))
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSizes.spacingItem),
                    Expanded(
                      child: _buildTextField(
                        context,
                        _weightCtrl,
                        '몸무게 (kg)',
                        keyboardType:
                            const TextInputType.numberWithOptions(
                                decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'[\d.]'))
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.spacingItem),
                _buildTextField(
                  context,
                  _ageCtrl,
                  '나이',
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly
                  ],
                ),
                const SizedBox(height: AppSizes.spacingSection),
                _SectionLabel(title: '섭취 목적'),
                const SizedBox(height: AppSizes.spacingItem),
                _PurposeDropdown(
                  value: _purpose,
                  onChanged: (v) => setState(() => _purpose = v),
                ),
                const SizedBox(height: AppSizes.spacingSection),
                SizedBox(
                  width: double.infinity,
                  height: AppSizes.buttonHeight,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _isSaving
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
                              '저장',
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.spacingSection),
              ],
            ],
          ),
        ),
      ),
      ), // PopScope
    );
  }

  Future<bool> _confirmDiscard(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('변경사항 저장'),
        content: const Text('저장하지 않은 변경사항이 있어요.\n저장하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), // 저장 안하고 나가기
            child: Text('나가기', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, null), // 취소 (머물기)
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true), // 저장하고 나가기
            style: ElevatedButton.styleFrom(minimumSize: Size.zero, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
            child: const Text('저장'),
          ),
        ],
      ),
    );
    if (result == true) {
      await _saveProfile();
      return true;
    }
    return result == false;
  }

  Widget _buildTextField(
    BuildContext context,
    TextEditingController ctrl,
    String label, {
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final theme = Theme.of(context);
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: TextStyle(color: theme.colorScheme.onSurface),
      decoration: InputDecoration(
        labelText: label,
      ),
    );
  }

  String _purposeLabel(String purpose) {
    const map = {
      'muscle_gain': '근육 증가',
      'diet': '다이어트',
      'health': '건강 유지',
      'recovery': '운동 회복',
      'etc': '기타',
    };
    return map[purpose] ?? purpose;
  }

  void _confirmSignOut(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('로그아웃'),
        content: const Text('로그아웃 하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) context.go(AppRoutes.login);
            },
            child: const Text('로그아웃',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _PurposeDropdown extends StatelessWidget {
  final String value;
  final void Function(String) onChanged;

  const _PurposeDropdown(
      {required this.value, required this.onChanged});

  static const _purposes = [
    ('muscle_gain', '근육 증가'),
    ('diet', '다이어트'),
    ('health', '건강 유지'),
    ('recovery', '운동 회복'),
    ('etc', '기타'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: theme.inputDecorationTheme.fillColor,
        borderRadius: BorderRadius.circular(AppSizes.inputRadius),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: theme.colorScheme.surface,
          style: TextStyle(color: theme.colorScheme.onSurface),
          items: _purposes.map((p) {
            return DropdownMenuItem<String>(
              value: p.$1,
              child: Text(p.$2),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String displayName;
  final String email;

  const _ProfileHeader(
      {required this.displayName, required this.email});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary,
                Color(0xFF6DD5A0),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              displayName.isNotEmpty
                  ? displayName[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSizes.spacingItem),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                email,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.bodySmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _InfoItem {
  final String label;
  final String value;
  const _InfoItem({required this.label, required this.value});
}

class _InfoCard extends StatelessWidget {
  final List<_InfoItem> items;
  const _InfoCard({required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          children: items.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.label,
                          style: theme.textTheme.bodyMedium),
                      Text(item.value,
                          style: theme.textTheme.titleMedium),
                    ],
                  ),
                ),
                if (i < items.length - 1) Divider(height: 1),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });
}

class _MenuCard extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Column(
            children: [
              ListTile(
                leading: Icon(
                  item.icon,
                  color: item.color ??
                      theme.colorScheme.onSurface.withOpacity(0.5),
                  size: 22,
                ),
                title: Text(
                  item.label,
                  style: TextStyle(
                      color: item.color ?? theme.colorScheme.onSurface,
                      fontSize: 15),
                ),
                trailing: item.color != null
                    ? null
                    : Icon(Icons.chevron_right,
                        color: theme.colorScheme.onSurface.withOpacity(0.3)),
                onTap: item.onTap,
              ),
              if (i < items.length - 1)
                Divider(height: 1, indent: 16, endIndent: 16),
            ],
          );
        }).toList(),
      ),
    );
  }
}
