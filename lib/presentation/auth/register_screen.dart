import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/auth/auth_controller.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../routing/app_router.dart';
import '../common/custom_button.dart';
import '../common/custom_text_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _displayNameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _passwordConfirmCtrl = TextEditingController();

  bool _obscurePw = true;
  bool _obscurePwConfirm = true;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _emailCtrl.dispose();
    _displayNameCtrl.dispose();
    _passwordCtrl.dispose();
    _passwordConfirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _onRegister() async {
    if (!_formKey.currentState!.validate()) return;

    await ref.read(authControllerProvider.notifier).registerWithEmail(
          _emailCtrl.text.trim(),
          _passwordCtrl.text,
          _displayNameCtrl.text.trim(),
        );

    if (!mounted) return;
    final state = ref.read(authControllerProvider);
    if (state.hasError) {
      SnackBarHelper.showError(context, state.error.toString());
    } else {
      context.go(AppRoutes.emailVerify);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.register),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSizes.spacingSection),
                  Text(
                    '계정 만들기',
                    style: theme.textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '정보를 입력하고 시작하세요',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSizes.spacingSection),
                  // 이메일
                  CustomTextField(
                    controller: _emailCtrl,
                    labelText: AppStrings.email,
                    hintText: 'example@email.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: AppSizes.spacingItem),
                  // 닉네임
                  CustomTextField(
                    controller: _displayNameCtrl,
                    labelText: '닉네임',
                    hintText: '표시될 이름',
                    textInputAction: TextInputAction.next,
                    validator: Validators.required,
                  ),
                  const SizedBox(height: AppSizes.spacingItem),
                  // 비밀번호
                  CustomTextField(
                    controller: _passwordCtrl,
                    labelText: AppStrings.password,
                    obscureText: _obscurePw,
                    textInputAction: TextInputAction.next,
                    validator: Validators.password,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePw
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: theme.colorScheme.onSurface.withOpacity(0.4),
                      ),
                      onPressed: () => setState(() => _obscurePw = !_obscurePw),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingItem),
                  // 비밀번호 확인
                  CustomTextField(
                    controller: _passwordConfirmCtrl,
                    labelText: AppStrings.passwordConfirm,
                    obscureText: _obscurePwConfirm,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _onRegister(),
                    validator: (v) =>
                        Validators.passwordConfirm(v, _passwordCtrl.text),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePwConfirm
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: theme.colorScheme.onSurface.withOpacity(0.4),
                      ),
                      onPressed: () =>
                          setState(() => _obscurePwConfirm = !_obscurePwConfirm),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingSection),
                  CustomButton(
                    label: AppStrings.register,
                    onPressed: _onRegister,
                    isLoading: isLoading,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
