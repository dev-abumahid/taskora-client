import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/constants/auth_messages.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/services/storage_service.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_background.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_card.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_google_button.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_or_divider.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_role_selector.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_text_field.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_repository.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class WebLoginPage extends ConsumerStatefulWidget {
  final String? redirectTo;
  final AuthRole? initialRole;
  final String? initialEmail;
  const WebLoginPage({
    super.key,
    this.redirectTo,
    this.initialRole,
    this.initialEmail,
  });

  @override
  ConsumerState<WebLoginPage> createState() => _WebLoginPageState();
}

class _WebLoginPageState extends ConsumerState<WebLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isGoogleLoading = false;
  late AuthRole _role;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole ?? AuthRole.seeker;
    if (widget.initialEmail != null) {
      _emailController.text = widget.initialEmail!;
    }
    if (widget.redirectTo != null && widget.redirectTo!.isNotEmpty) {
      StorageService.savePendingPostAuthRedirect(
        widget.redirectTo,
        role: _role == AuthRole.provider
            ? AppConstants.roleProvider
            : AppConstants.roleSeeker,
      );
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

    // Hide any lingering snackbars (e.g., from a recent logout)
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

    final tokenRole = state.authResponse!.user.role;
    final effectiveRole = tokenRole.isNotEmpty ? tokenRole : selectedRoleString;

    final candidateRedirect =
        widget.redirectTo ?? state.authResponse!.pendingRedirectTo;
    context.go(
      AuthRepository.resolvePostAuthDestination(
        redirectTo: candidateRedirect,
        role: effectiveRole,
      ),
    );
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
        return;
      }
      if (!state.isAuthenticated) return;

      final tokenRole = state.authResponse!.user.role;
      final effectiveRole = tokenRole.isNotEmpty
          ? tokenRole
          : selectedRoleString;
      final candidateRedirect =
          widget.redirectTo ?? state.authResponse!.pendingRedirectTo;
      context.go(
        AuthRepository.resolvePostAuthDestination(
          redirectTo: candidateRedirect,
          role: effectiveRole,
        ),
      );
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
          duration: const Duration(seconds: 4),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authViewmodelProvider).isLoading;
    final isSeeker = _role == AuthRole.seeker;

    return AuthBackground(
      onBack: () {
        StorageService.clearPendingPostAuthRedirect();
        if (GoRouter.of(context).canPop()) {
          context.pop();
        } else {
          context.go(RouteNames.landing);
        }
      },
      child: AuthCard(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _AuthLogo(),

              // const SizedBox(height: AppDimens.md),
              Text(
                'Log in',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppDimens.xs),

              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Welcome back! ',
                      style: TextStyle(
                        color: AppColors.primaryNew,
                        fontWeight: FontWeight.w600,
                        fontSize: AppDimens.fontMd,
                      ),
                    ),
                    TextSpan(
                      text: isSeeker
                          ? 'Sign in to your account.'
                          : 'Sign in as a service provider.',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppDimens.fontMd,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.md),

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
                label: 'Password',
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _onSignIn(),
                trailing: GestureDetector(
                  onTap: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  child: _PasswordToggleLabel(obscure: _obscurePassword),
                ),
                // validator: Validators.password,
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
                    onTap: () => context.go(
                      RouteNames.register,
                      extra: {
                        'redirectTo': widget.redirectTo,
                        'initialRole': widget.initialRole,
                      },
                    ),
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
            ],
          ),
        ),
      ),
    );
  }
}

// ── Private widgets ───────────────────────────────────────────────────────────

class _AuthLogo extends StatelessWidget {
  const _AuthLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      // height: AppDimens.iconXxl + AppDimens.xs,
      // padding: const EdgeInsets.all(AppDimens.sm),
      // decoration: BoxDecoration(
      //   color: Colors.white,
      //   shape: BoxShape.circle,
      //   boxShadow: [
      //     BoxShadow(
      //       color: AppColors.primary.withOpacity(0.15),
      //       blurRadius: 12,
      //       offset: const Offset(0, 4),
      //     ),
      //   ],
      // ),
      child: Image.asset(
        'assets/logos/taskora_logo_icon_figma.png',
        fit: BoxFit.contain,
      ),
    );
  }
}

class _PasswordToggleLabel extends StatelessWidget {
  final bool obscure;
  const _PasswordToggleLabel({required this.obscure});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          size: AppDimens.iconSm,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: AppDimens.xxs + AppDimens.xxs),
        Text(
          obscure ? 'Hide' : 'Show',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppDimens.fontMd,
          ),
        ),
      ],
    );
  }
}
