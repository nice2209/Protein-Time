import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routing/app_router.dart';
import '../common/custom_button.dart';
import '../common/custom_text_field.dart';
import '../common/loading_overlay.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  int _logoTapCount = 0;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeCtrl,
      curve: Curves.easeIn,
    );
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _onForgotPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      SnackBarHelper.showWarning(context, '이메일을 먼저 입력해주세요');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      SnackBarHelper.showSuccess(context, '비밀번호 재설정 이메일을 발송했습니다');
    } catch (e) {
      if (!mounted) return;
      SnackBarHelper.showError(context, e.toString());
    }
  }

  Future<void> _navigateAfterAuth() async {
    if (!mounted) return;
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) {
      context.go(AppRoutes.login);
      return;
    }
    await user.reload();
    if (!mounted) return;
    if (!user.emailVerified) {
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

  Future<void> _onLogin() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authControllerProvider.notifier).signInWithEmail(
          _emailCtrl.text.trim(),
          _passwordCtrl.text,
        );
    if (!mounted) return;
    final state = ref.read(authControllerProvider);
    if (state.hasError) {
      SnackBarHelper.showError(context, state.error.toString());
    } else {
      await _navigateAfterAuth();
    }
  }

  // Google 로그인: 이메일 인증 체크 없이 isOnboarded 기준으로 분기
  Future<void> _navigateAfterGoogleAuth() async {
    if (!mounted) return;
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) {
      context.go(AppRoutes.login);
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

  Future<void> _onGoogleLogin() async {
    await ref.read(authControllerProvider.notifier).signInWithGoogle();
    if (!mounted) return;
    final state = ref.read(authControllerProvider);
    if (state.hasError) {
      SnackBarHelper.showError(context, state.error.toString());
    } else {
      await _navigateAfterGoogleAuth();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    final theme = Theme.of(context);

    return Scaffold(
      body: LoadingOverlay(
        isLoading: isLoading,
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 64),
                    // 로고 이미지
                    GestureDetector(
                      onTap: () {
                        _logoTapCount++;
                        if (_logoTapCount == 7) {
                          _logoTapCount = 0;
                          SnackBarHelper.showInfo(context, '🕵️ 개발자 모드 활성화! ...는 없고요, 그냥 열심히 하세요 💪');
                        }
                      },
                      child: Image.asset(
                        'assets/images/main_logo.png',
                        width: 120,
                        height: 120,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // 앱 이름
                    const Text(
                      '프로틴타임',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '나만의 단백질 루틴을 시작하세요',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 48),
                    // 이메일 필드
                    CustomTextField(
                      controller: _emailCtrl,
                      labelText: AppStrings.email,
                      hintText: 'example@email.com',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: Validators.email,
                    ),
                    const SizedBox(height: AppSizes.spacingItem),
                    // 비밀번호 필드
                    CustomTextField(
                      controller: _passwordCtrl,
                      labelText: AppStrings.password,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _onLogin(),
                      validator: Validators.password,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: theme.colorScheme.onSurface.withOpacity(0.4),
                        ),
                        onPressed: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    // 비밀번호 찾기
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _onForgotPassword,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          '비밀번호를 잊으셨나요?',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacingSection),
                    // 로그인 버튼
                    CustomButton(
                      label: AppStrings.login,
                      onPressed: _onLogin,
                      isLoading: isLoading,
                    ),
                    const SizedBox(height: AppSizes.spacingItem),
                    // 회원가입 이동
                    TextButton(
                      onPressed: () => context.push(AppRoutes.register),
                      child: Text(
                        '계정이 없으신가요?  회원가입',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacingSection),
                    // 구분선
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            '또는',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: AppSizes.spacingSection),
                    // Google 로그인
                    OutlinedButton.icon(
                      onPressed: isLoading ? null : _onGoogleLogin,
                      icon: const _GoogleGIcon(size: 20),
                      label: const Text('Google로 시작하기'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(
                            double.infinity, AppSizes.buttonHeight),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSizes.buttonRadius),
                        ),
                        side: BorderSide(
                          color: theme.dividerColor,
                        ),
                        foregroundColor: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleGIcon extends StatelessWidget {
  const _GoogleGIcon({this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GoogleGPainter(),
        size: Size(size, size),
      ),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double sw = w * 0.2;
    final double pad = sw / 2;
    final Rect rect = Rect.fromLTWH(pad, pad, w - 2 * pad, h - 2 * pad);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.butt
      ..isAntiAlias = true;

    const double deg = 3.14159265 / 180;

    paint.color = const Color(0xFF4285F4); // Blue
    canvas.drawArc(rect, -30 * deg, 125 * deg, false, paint);

    paint.color = const Color(0xFF34A853); // Green
    canvas.drawArc(rect, 95 * deg, 85 * deg, false, paint);

    paint.color = const Color(0xFFFBBC05); // Yellow
    canvas.drawArc(rect, 180 * deg, 65 * deg, false, paint);

    paint.color = const Color(0xFFEA4335); // Red
    canvas.drawArc(rect, 245 * deg, 145 * deg, false, paint);

    // Blue crossbar
    final barPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF4285F4);
    canvas.drawRect(
      Rect.fromLTRB(w / 2 - sw * 0.3, h / 2 - sw / 2, w - pad, h / 2 + sw / 2),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
