import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../presentation/splash/splash_screen.dart';
import '../presentation/auth/login_screen.dart';
import '../presentation/auth/register_screen.dart';
import '../presentation/auth/email_verify_screen.dart';
import '../presentation/onboarding/onboarding_screen.dart';
import '../presentation/onboarding/ai_result_screen.dart';
import '../presentation/home/home_screen.dart';
import '../presentation/profile/profile_screen.dart';
import '../presentation/profile/account_screen.dart';
import '../presentation/profile/bug_report_screen.dart';
import '../presentation/settings/intake_settings_screen.dart';
import '../presentation/settings/protein_settings_screen.dart';
import '../presentation/settings/notification_settings_screen.dart';
import '../presentation/records/intake_records_screen.dart';
import '../presentation/device/device_screen.dart';

part 'app_router.g.dart';

abstract class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String emailVerify = '/email-verify';
  static const String onboarding = '/onboarding';
  static const String aiResult = '/ai-result';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String account = '/account';
  static const String intakeSettings = '/settings/intake';
  static const String proteinSettings = '/settings/protein';
  static const String notificationSettings = '/settings/notification';
  static const String records = '/records';
  static const String device = '/device';
  static const String bugReport = '/bug-report';
}

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.emailVerify,
        builder: (context, state) => const EmailVerifyScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiResult,
        builder: (context, state) => const AiResultScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (context, state) => const AccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.intakeSettings,
        builder: (context, state) => const IntakeSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.proteinSettings,
        builder: (context, state) => const ProteinSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.notificationSettings,
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.records,
        builder: (context, state) => const IntakeRecordsScreen(),
      ),
      GoRoute(
        path: AppRoutes.device,
        builder: (context, state) => const DeviceScreen(),
      ),
      GoRoute(
        path: AppRoutes.bugReport,
        builder: (context, state) => const BugReportScreen(),
      ),
    ],
  );
}
