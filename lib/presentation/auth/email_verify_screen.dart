import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routing/app_router.dart';

class EmailVerifyScreen extends ConsumerStatefulWidget {
  const EmailVerifyScreen({super.key});

  @override
  ConsumerState<EmailVerifyScreen> createState() =>
      _EmailVerifyScreenState();
}

class _EmailVerifyScreenState extends ConsumerState<EmailVerifyScreen> {
  Timer? _pollTimer;
  Timer? _cooldownTimer;
  bool _resending = false;
  int _cooldownSeconds = 0;

  @override
  void initState() {
    super.initState();
    // 3초마다 인증 여부 확인
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      await ref.read(authRepositoryProvider).reloadUser();
      final verified = ref.read(authRepositoryProvider).isEmailVerified;
      if (verified && mounted) {
        _pollTimer?.cancel();
        context.go(AppRoutes.onboarding);
      }
    });
  }

  void _startCooldown() {
    setState(() => _cooldownSeconds = 60);
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _cooldownSeconds--);
      if (_cooldownSeconds <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _resend() async {
    if (_cooldownSeconds > 0) return;
    setState(() => _resending = true);
    try {
      await ref.read(authRepositoryProvider).sendEmailVerification();
      if (!mounted) return;
      _startCooldown();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('인증 이메일을 재발송했습니다'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  Future<void> _checkNow() async {
    await ref.read(authRepositoryProvider).reloadUser();
    final verified = ref.read(authRepositoryProvider).isEmailVerified;
    if (!mounted) return;
    if (verified) {
      _pollTimer?.cancel();
      context.go(AppRoutes.onboarding);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('아직 인증되지 않았습니다. 이메일을 확인해주세요.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email =
        ref.watch(authRepositoryProvider).currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('이메일 인증'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () async {
            _pollTimer?.cancel();
            await ref.read(authRepositoryProvider).signOut();
            if (context.mounted) context.go(AppRoutes.login);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 48),
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mark_email_unread_outlined,
                  color: AppColors.primary, size: 48),
            ),
            const SizedBox(height: 32),
            const Text(
              '이메일을 확인해주세요',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$email\n으로 인증 링크를 발송했습니다.\n링크를 클릭하면 자동으로 진행됩니다.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 48),
            // 인증 확인 버튼
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _checkNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.check_circle_outline,
                    color: Colors.white),
                label: const Text(
                  '인증 완료 확인',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 재발송 버튼
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: (_resending || _cooldownSeconds > 0) ? null : _resend,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.surfaceVariant),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: _resending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppColors.primary),
                      )
                    : const Icon(Icons.refresh,
                        color: AppColors.textSecondary),
                label: Text(
                  _cooldownSeconds > 0
                      ? '재발송 가능까지 ${_cooldownSeconds}초'
                      : '인증 이메일 재발송',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
            const Spacer(),
            const Text(
              '스팸함도 확인해보세요',
              style: TextStyle(
                  color: AppColors.textHint, fontSize: 12),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
