import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routing/app_router.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) {
      context.go(AppRoutes.login);
    } else {
      // 이메일 인증 여부 확인
      await user.reload();
      if (!user.emailVerified) {
        if (!mounted) return;
        context.go(AppRoutes.emailVerify);
        return;
      }
      // isOnboarded 확인 후 분기
      try {
        final doc = await ref
            .read(firestoreDataSourceProvider)
            .userDoc(user.uid)
            .get();
        final data = doc.data();
        final isOnboarded = data?['isOnboarded'] == true;
        if (!mounted) return;
        context.go(isOnboarded ? AppRoutes.home : AppRoutes.onboarding);
      } catch (_) {
        if (!mounted) return;
        context.go(AppRoutes.onboarding);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 로고
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Center(
                child: Text(
                  'PT',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '프로틴타임',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '나만의 단백질 루틴',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 60),
            const CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 2,
            ),
          ],
        ),
      ),
      bottomNavigationBar: const Padding(
        padding: EdgeInsets.only(bottom: 40),
        child: Text(
          'v1.0.0',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textHint, fontSize: 12),
        ),
      ),
    );
  }
}
