import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routing/app_router.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _fadeController.forward();
    _navigate();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _requestNotificationPermissionIfNeeded() async {
    if (kIsWeb) return;
    final prefs = await SharedPreferences.getInstance();
    final alreadyAsked =
        prefs.getBool('notification_permission_asked') ?? false;
    if (alreadyAsked) return;

    if (!mounted) return;
    final granted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('알림 권한 필요'),
        content: const Text(
          '섭취 시간 알림을 받으려면 알림 권한이 필요합니다.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('나중에'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('허용'),
          ),
        ],
      ),
    );

    await prefs.setBool('notification_permission_asked', true);

    if (granted == true) {
      await Permission.notification.request();
    } else {
      if (mounted) {
        SnackBarHelper.showInfo(context, '알림 설정에서 언제든 변경할 수 있습니다');
      }
    }
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    await _requestNotificationPermissionIfNeeded();
    if (!mounted) return;

    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) {
      context.go(AppRoutes.login);
    } else {
      await user.reload();
      // Google 계정은 이미 인증된 상태이므로 emailVerified 체크 건너뜀
      final isGoogleUser = user.providerData
          .any((p) => p.providerId == 'google.com');
      if (!isGoogleUser && !user.emailVerified) {
        if (!mounted) return;
        context.go(AppRoutes.emailVerify);
        return;
      }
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.primary;
    final textColor = Colors.white;
    final subtitleColor = Colors.white.withOpacity(0.75);

    return Scaffold(
      backgroundColor: bgColor,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 로고 이미지
              Image.asset(
                'assets/images/main_logo.png',
                width: 160,
                height: 160,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),
              Text(
                '나만의 단백질 루틴',
                style: TextStyle(
                  color: subtitleColor,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 64),
              // 커스텀 스피너 이미지
              _RotatingSpinner(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 40),
        child: Text(
          'v1.0.0',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
        ),
      ),
    );
  }
}

class _RotatingSpinner extends StatefulWidget {
  @override
  State<_RotatingSpinner> createState() => _RotatingSpinnerState();
}

class _RotatingSpinnerState extends State<_RotatingSpinner>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _ctrl,
      child: Image.asset(
        'assets/images/loading_spinner.png',
        width: 40,
        height: 40,
        fit: BoxFit.contain,
      ),
    );
  }
}
