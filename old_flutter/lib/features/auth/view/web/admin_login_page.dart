import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_background.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_card.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_text_field.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class AdminLoginPage extends ConsumerStatefulWidget {
  const AdminLoginPage({super.key});

  @override
  ConsumerState<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends ConsumerState<AdminLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    await ref
        .read(authViewmodelProvider.notifier)
        .login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          isAdminLogin: true,
        );
    if (!mounted) return;

    final authState = ref.read(authViewmodelProvider).asData?.value;
    if (authState == null) return;

    if (authState.errorMessage != null) {
      _showError(authState.errorMessage!);
      return;
    }
    if (!authState.isAuthenticated) return;

    if (!mounted) return;
    context.go(RouteNames.adminDashboard);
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
          duration: const Duration(seconds: 4),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authViewmodelProvider).isLoading;

    return AuthBackground(
      onBack: () => GoRouter.of(context).canPop()
          ? context.pop()
          : context.go(RouteNames.landing),
      child: AuthCard(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _AdminAuthLogo(),
              const SizedBox(height: AppDimens.md),

              Text(
                'Admin Portal',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppDimens.xs),

              const Text(
                'Sign in with your administrator credentials.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppDimens.fontMd,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimens.xl),

              AuthTextField(
                controller: _emailController,
                label: 'Admin email',
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: AppDimens.md),

              AuthTextField(
                controller: _passwordController,
                label: 'Password',
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _onSignIn(),
                trailing: GestureDetector(
                  onTap: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  child: _PasswordToggleLabel(obscure: _obscurePassword),
                ),
              ),
              const SizedBox(height: AppDimens.sm),

              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => context.go(RouteNames.forgotPassword),
                  child: const Text(
                    'Forget your password?',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w500,
                      fontSize: AppDimens.fontMd,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.lg),

              PrimaryButton(
                label: 'Sign in',
                isLoading: isLoading,
                borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                height: AppDimens.buttonHeight + AppDimens.xs,
                onPressed: _onSignIn,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Private widgets ───────────────────────────────────────────────────────────

class _AdminAuthLogo extends StatelessWidget {
  const _AdminAuthLogo();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.admin_panel_settings_rounded,
            color: AppColors.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: AppDimens.sm),
        AppConstants.companyLogoPath.isNotEmpty
            ? Image.asset(
                AppConstants.companyLogoPath,
                height: AppDimens.iconXxl,
                fit: BoxFit.contain,
              )
            : Text(
                AppConstants.companyName,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: AppDimens.fontXl,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ],
    );
  }
}

class _PasswordToggleLabel extends StatelessWidget {
  final bool obscure;
  const _PasswordToggleLabel({required this.obscure});

  @override
  Widget build(BuildContext context) {
    return Text(
      obscure ? 'Show' : 'Hide',
      style: const TextStyle(
        color: AppColors.accent,
        fontWeight: FontWeight.w500,
        fontSize: AppDimens.fontSm,
      ),
    );
  }
}
