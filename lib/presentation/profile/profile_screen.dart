import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/home/home_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routing/app_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userStreamProvider);
    final profile = ref.watch(userProfileProvider);
    final authUser = ref.watch(authRepositoryProvider).currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('프로필'),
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
            // 프로필 헤더
            _ProfileHeader(
              displayName: userAsync.maybeWhen(
                data: (d) => d?['displayName'] as String? ?? '',
                orElse: () => '',
              ),
              email: authUser?.email ?? '',
            ),
            const SizedBox(height: 24),

            // 신체 정보
            if (profile != null) ...[
              _SectionTitle(title: '신체 정보'),
              const SizedBox(height: 12),
              _InfoCard(items: [
                _InfoItem(
                    label: '키',
                    value: '${profile.height.toStringAsFixed(0)} cm'),
                _InfoItem(
                    label: '몸무게',
                    value: '${profile.weight.toStringAsFixed(0)} kg'),
                if (profile.muscleMass != null)
                  _InfoItem(
                      label: '근육량',
                      value:
                          '${profile.muscleMass!.toStringAsFixed(0)} kg'),
                _InfoItem(label: '나이', value: '${profile.age}세'),
              ]),
              const SizedBox(height: 16),
              _SectionTitle(title: '섭취 목적'),
              const SizedBox(height: 12),
              _InfoCard(items: [
                _InfoItem(
                    label: '목적',
                    value: _purposeLabel(profile.purpose)),
                _InfoItem(
                    label: '하루 섭취 횟수',
                    value: '${profile.dailyIntakeCount}회'),
              ]),
              const SizedBox(height: 16),
            ],

            // 설정 메뉴
            _SectionTitle(title: '설정'),
            const SizedBox(height: 12),
            _MenuCard(items: [
              _MenuItem(
                icon: Icons.settings_outlined,
                label: '섭취 설정',
                onTap: () => context.push(AppRoutes.intakeSettings),
              ),
              _MenuItem(
                icon: Icons.science_outlined,
                label: '프로틴 설정',
                onTap: () => context.push(AppRoutes.proteinSettings),
              ),
              _MenuItem(
                icon: Icons.notifications_outlined,
                label: '알림 설정',
                onTap: () =>
                    context.push(AppRoutes.notificationSettings),
              ),
            ]),
            const SizedBox(height: 16),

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
            const SizedBox(height: 32),
          ],
        ),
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
        backgroundColor: AppColors.surface,
        title: const Text('로그아웃',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('로그아웃 하시겠습니까?',
            style: TextStyle(color: AppColors.textSecondary)),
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

class _ProfileHeader extends StatelessWidget {
  final String displayName;
  final String email;

  const _ProfileHeader(
      {required this.displayName, required this.email});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              displayName.isNotEmpty
                  ? displayName[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              displayName,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              email,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                          style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14)),
                      Text(item.value,
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                if (i < items.length - 1)
                  const Divider(height: 1, color: AppColors.surfaceVariant),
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
  const _MenuItem(
      {required this.icon,
      required this.label,
      required this.onTap,
      this.color});
}

class _MenuCard extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Column(
            children: [
              ListTile(
                leading: Icon(item.icon,
                    color: item.color ?? AppColors.textSecondary,
                    size: 22),
                title: Text(
                  item.label,
                  style: TextStyle(
                      color: item.color ?? AppColors.textPrimary,
                      fontSize: 15),
                ),
                trailing: item.color != null
                    ? null
                    : const Icon(Icons.chevron_right,
                        color: AppColors.textHint),
                onTap: item.onTap,
              ),
              if (i < items.length - 1)
                const Divider(
                    height: 1, indent: 16, endIndent: 16,
                    color: AppColors.surfaceVariant),
            ],
          );
        }).toList(),
      ),
    );
  }
}
