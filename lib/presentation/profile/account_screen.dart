import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/home/home_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/error_handler.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routing/app_router.dart';


class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authRepositoryProvider).currentUser;
    final userAsync = ref.watch(userStreamProvider);

    final displayName = userAsync.maybeWhen(
      data: (d) => d?['displayName'] as String? ?? '',
      orElse: () => '',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('계정 관리'),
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
            const Text('계정 정보',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    _InfoRow(
                        label: '닉네임', value: displayName),
                    const Divider(
                        height: 1, color: AppColors.surfaceVariant),
                    _InfoRow(
                        label: '이메일',
                        value: authUser?.email ?? ''),
                    const Divider(
                        height: 1, color: AppColors.surfaceVariant),
                    _InfoRow(
                        label: '로그인 방식',
                        value: authUser?.providerData.isNotEmpty == true
                            ? _providerLabel(
                                authUser!.providerData.first.providerId)
                            : '-'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('계정 관리',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.edit_outlined,
                        color: AppColors.textSecondary, size: 22),
                    title: const Text('온보딩 재설정',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15)),
                    trailing: const Icon(Icons.chevron_right,
                        color: AppColors.textHint),
                    onTap: () => context.push(AppRoutes.onboarding),
                  ),
                  const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: AppColors.surfaceVariant),
                  ListTile(
                    leading: const Icon(Icons.bug_report_outlined,
                        color: AppColors.textSecondary, size: 22),
                    title: const Text('버그 신고',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15)),
                    trailing: const Icon(Icons.chevron_right,
                        color: AppColors.textHint),
                    onTap: () => context.push(AppRoutes.bugReport),
                  ),
                  const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: AppColors.surfaceVariant),
                  ListTile(
                    leading: const Icon(Icons.logout,
                        color: AppColors.error, size: 22),
                    title: const Text('로그아웃',
                        style: TextStyle(
                            color: AppColors.error, fontSize: 15)),
                    onTap: () => _confirmSignOut(context, ref),
                  ),
                  const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: AppColors.surfaceVariant),
                  ListTile(
                    leading: const Icon(Icons.delete_forever_outlined,
                        color: AppColors.error, size: 22),
                    title: const Text('회원 탈퇴',
                        style: TextStyle(
                            color: AppColors.error, fontSize: 15)),
                    onTap: () => _confirmDeleteAccount(context, ref),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Center(
              child: Text('v1.0.0',
                  style: TextStyle(
                      color: AppColors.textHint, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  String _providerLabel(String providerId) {
    switch (providerId) {
      case 'password':
        return '이메일';
      case 'google.com':
        return 'Google';
      default:
        return providerId;
    }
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

  void _confirmDeleteAccount(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('회원 탈퇴',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          '계정을 삭제하면 모든 데이터가 영구적으로 삭제됩니다. 이 작업은 되돌릴 수 없습니다.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteAccount(context, ref);
            },
            child: const Text('탈퇴',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount(
      BuildContext context, WidgetRef ref) async {
    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    if (uid == null) return;

    try {
      // 1. Firestore 데이터 삭제 (intake_records + users/{uid})
      await ref
          .read(firestoreDataSourceProvider)
          .deleteUserData(uid);

      // 2. Firebase Auth 계정 삭제
      await ref
          .read(authRepositoryProvider)
          .currentUser
          ?.delete();

      if (context.mounted) context.go(AppRoutes.login);
    } catch (e) {
      if (context.mounted) {
        SnackBarHelper.showError(
            context, ErrorHandler.getMessage(e));
      }
    }
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14)),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
