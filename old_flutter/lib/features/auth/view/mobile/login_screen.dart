import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_google_button.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_or_divider.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_role_selector.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_text_field.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final String? redirectTo;
  final String? initialEmail;
  const LoginScreen({super.key, this.redirectTo, this.initialEmail});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isGoogleLoading = false;
  AuthRole _role = AuthRole.seeker;

  @override
  void initState() {
    super.initState();
    if (widget.initialEmail != null) {
      _emailController.text = widget.initialEmail!;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    final selectedRoleString = _role == AuthRole.provider
        ? AppConstants.roleProvider
        : AppConstants.roleSeeker;

    await ref
        .read(authViewmodelProvider.notifier)
        .login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          selectedRole: selectedRoleString,
        );
    if (!mounted) return;

    final state = ref.read(authViewmodelProvider).asData?.value;
    if (state == null) return;

    if (state.errorMessage != null) {
      _showError(state.errorMessage!);
      return;
    }
    if (!state.isAuthenticated) return;
  }

  Future<void> _onGoogleSignIn() async {
    if (_isGoogleLoading) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    final selectedRoleString = _role == AuthRole.provider
        ? AppConstants.roleProvider
        : AppConstants.roleSeeker;

    setState(() => _isGoogleLoading = true);
    try {
      await ref
          .read(authViewmodelProvider.notifier)
          .signInWithGoogle(
            selectedRole: selectedRoleString,
            redirectTo: widget.redirectTo,
          );
      if (!mounted) return;

      final state = ref.read(authViewmodelProvider).asData?.value;
      if (state == null) return;

      if (state.errorMessage != null) {
        _showError(state.errorMessage!);
      }
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authViewmodelProvider).isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.lg,
            vertical: AppDimens.xl,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: AppDimens.xl),
                // Logo
                Image.asset(
                  'assets/logos/taskora_logo.png',
                  fit: BoxFit.contain,
                  height: 45,
                ),

                const SizedBox(height: AppDimens.lg),

                Text(
                  'Log in',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimens.xs),

                RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: 'Welcome back! ',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: AppDimens.fontMd,
                        ),
                      ),
                      TextSpan(
                        text: 'Sign in to your account',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppDimens.fontMd,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimens.xl),

                AuthRoleSelector(
                  selectedRole: _role,
                  onRoleChanged: (r) => setState(() => _role = r),
                ),
                const SizedBox(height: AppDimens.xl),

                AuthTextField(
                  controller: _emailController,
                  label: 'Your email',
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: AppDimens.md),

                AuthTextField(
                  controller: _passwordController,
                  label: 'Your password',
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _onSignIn(),
                  trailing: GestureDetector(
                    onTap: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: AppDimens.iconSm,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppDimens.xxs),
                        Text(
                          _obscurePassword ? 'Hide' : 'Show',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: AppDimens.fontMd,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.sm),

                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => context.push(RouteNames.forgotPassword),
                    child: const Text(
                      'Forget your password?',
                      style: TextStyle(
                        color: AppColors
                            .accent, // Using primary or accent depending on theme
                        fontWeight: FontWeight.w600,
                        fontSize: AppDimens.fontSmMd,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.xl),

                PrimaryButton(
                  label: 'Sign in',
                  isLoading: isLoading && !_isGoogleLoading,
                  borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                  height: AppDimens.buttonHeight + AppDimens.xs,
                  onPressed: _isGoogleLoading ? () {} : _onSignIn,
                ),
                const SizedBox(height: AppDimens.md),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account? ",
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppDimens.fontMd,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push(RouteNames.register),
                      child: const Text(
                        'Create One',
                        style: TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w600,
                          fontSize: AppDimens.fontMd,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.md),
                const AuthOrDivider(),
                const SizedBox(height: AppDimens.md),
                AuthGoogleButton(
                  isLoading: _isGoogleLoading,
                  onPressed: isLoading ? null : _onGoogleSignIn,
                ),
                const SizedBox(height: AppDimens.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
