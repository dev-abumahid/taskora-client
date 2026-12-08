import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_google_button.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_or_divider.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_role_selector.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_text_field.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_repository.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class MobileSignupPage extends ConsumerStatefulWidget {
  final String? redirectTo;
  final AuthRole? initialRole;
  const MobileSignupPage({super.key, this.redirectTo, this.initialRole});

  @override
  ConsumerState<MobileSignupPage> createState() => _MobileSignupPageState();
}

class _MobileSignupPageState extends ConsumerState<MobileSignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false;
  bool _isGoogleLoading = false;
  late AuthRole _role;

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole ?? AuthRole.seeker;

    _termsRecognizer = TapGestureRecognizer()..onTap = _onTermsTap;
    _privacyRecognizer = TapGestureRecognizer()..onTap = _onPrivacyTap;
  }

  void _onTermsTap() {
    context.push(AppRoutes.termsOfService);
  }

  void _onPrivacyTap() {
    context.push(AppRoutes.privacyPolicy);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onGoogleSignUp() async {
    if (_isGoogleLoading) return;

    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please agree to the Terms and Privacy Policy.'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final roleString = _role == AuthRole.seeker
        ? AppConstants.roleSeeker
        : AppConstants.roleProvider;

    setState(() => _isGoogleLoading = true);
    try {
      await ref
          .read(authViewmodelProvider.notifier)
          .signInWithGoogle(
            selectedRole: roleString,
            redirectTo: widget.redirectTo,
          );
      if (!mounted) return;

      final state = ref.read(authViewmodelProvider).asData?.value;
      if (state == null) return;

      if (state.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.errorMessage!),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (state.isAuthenticated) {
        final role = state.authResponse!.user.role;
        context.go(
          AuthRepository.resolvePostAuthDestination(
            redirectTo: widget.redirectTo ?? state.authResponse!.pendingRedirectTo,
            role: role,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  Future<void> _onCreate() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please agree to the Terms and Privacy Policy.'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final roleString = _role == AuthRole.seeker
        ? AppConstants.roleSeeker
        : AppConstants.roleProvider;

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();

    await ref
        .read(authViewmodelProvider.notifier)
        .register(
          firstName: firstName,
          lastName: lastName,
          email: _emailController.text.trim(),
          password: _passwordController.text,
          role: roleString,
          pendingRedirectTo: widget.redirectTo,
        );

    if (!mounted) return;
    ref
        .read(authViewmodelProvider)
        .whenOrNull(
          data: (state) {
            if (state.errorMessage != null) {
              final errMsg = state.errorMessage!.toLowerCase();
              if (errMsg.contains('already registered') ||
                  errMsg.contains('already exists')) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Email already registered. Please sign in.'),
                    backgroundColor: AppColors.error,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage!),
                    backgroundColor: AppColors.error,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            } else if (state.awaitingEmailConfirmation) {
              context.push(
                '/verify-email',
                extra: _emailController.text.trim(),
              );
            } else if (state.isAuthenticated) {
              final role = state.authResponse!.user.role;
              context.go(
                AuthRepository.resolvePostAuthDestination(
                  redirectTo:
                      widget.redirectTo ??
                      state.authResponse!.pendingRedirectTo,
                  role: role,
                ),
              );
            }
          },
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
            vertical: AppDimens.lg,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: AppDimens.md),
                // Logo
                Image.asset(
                  'assets/logos/taskora_logo.png',
                  fit: BoxFit.contain,
                  height: 45,
                ),
                const SizedBox(height: AppDimens.lg),

                Text(
                  'Create Account',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimens.xs),

                const Text(
                  'Join and start connecting today.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppDimens.fontMd,
                  ),
                ),
                const SizedBox(height: AppDimens.lg),

                AuthRoleSelector(
                  selectedRole: _role,
                  onRoleChanged: (r) => setState(() => _role = r),
                ),
                const SizedBox(height: AppDimens.xl),

                Row(
                  spacing: AppDimens.md,
                  children: [
                    Expanded(
                      child: AuthTextField(
                        controller: _firstNameController,
                        label: 'First Name',
                        validator: (v) => Validators.name(v, 'First name'),
                      ),
                    ),
                    Expanded(
                      child: AuthTextField(
                        controller: _lastNameController,
                        label: 'Last Name',
                        validator: (v) => Validators.name(v, 'Last name'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.md),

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
                  validator: Validators.password,
                ),
                const SizedBox(height: AppDimens.md),

                AuthTextField(
                  controller: _confirmPasswordController,
                  label: 'Confirm Password',
                  obscureText: _obscureConfirmPassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _onCreate(),
                  trailing: GestureDetector(
                    onTap: () => setState(
                      () => _obscureConfirmPassword = !_obscureConfirmPassword,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: AppDimens.iconSm,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppDimens.xxs),
                        Text(
                          _obscureConfirmPassword ? 'Hide' : 'Show',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: AppDimens.fontMd,
                          ),
                        ),
                      ],
                    ),
                  ),
                  validator: (v) => v != _passwordController.text
                      ? 'Passwords do not match'
                      : null,
                ),
                const SizedBox(height: AppDimens.md),

                // Terms checkbox
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: _agreedToTerms,
                        activeColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        onChanged: (v) =>
                            setState(() => _agreedToTerms = v ?? false),
                      ),
                    ),
                    const SizedBox(width: AppDimens.sm),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: AppDimens.fontMd,
                          ),
                          children: [
                            TextSpan(text: 'I agree to the '),
                            TextSpan(
                              text: 'Terms of use',
                              recognizer: _termsRecognizer,
                              style: TextStyle(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.accent,
                              ),
                            ),
                            TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Privacy Policy',
                              recognizer: _privacyRecognizer,
                              style: TextStyle(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.xl),

                PrimaryButton(
                  label: 'Create',
                  isLoading: isLoading && !_isGoogleLoading,
                  borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                  height: AppDimens.buttonHeight + AppDimens.xs,
                  onPressed: (_agreedToTerms && !isLoading && !_isGoogleLoading)
                      ? _onCreate
                      : () {},
                  color: (_agreedToTerms && !isLoading && !_isGoogleLoading)
                      ? AppColors.primary
                      : AppColors.textGrey100,
                ),
                const SizedBox(height: AppDimens.md),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Already have an account? ',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppDimens.fontMd,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        final email = _emailController.text.trim();
                        if (email.isNotEmpty) {
                          final encodedEmail = Uri.encodeComponent(email);
                          context.push(
                            '${RouteNames.login}?email=$encodedEmail',
                          );
                        } else {
                          context.push(RouteNames.login);
                        }
                      },
                      child: const Text(
                        'Sign in',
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
                  onPressed: isLoading ? null : _onGoogleSignUp,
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
