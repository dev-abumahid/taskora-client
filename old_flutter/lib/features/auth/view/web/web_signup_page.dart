import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/services/storage_service.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/auth/model/referral_validation_response.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_repository.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_background.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_card.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_google_button.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_or_divider.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_role_selector.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_text_field.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class WebSignupPage extends ConsumerStatefulWidget {
  final String? redirectTo;
  final AuthRole? initialRole;
  final String? referralCode;
  const WebSignupPage({
    super.key,
    this.redirectTo,
    this.initialRole,
    this.referralCode,
  });

  @override
  ConsumerState<WebSignupPage> createState() => _WebSignupPageState();
}

class _WebSignupPageState extends ConsumerState<WebSignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false;
  late AuthRole _role;

  // Referral state
  String? _activeReferralCode;
  bool _isValidatingOnCreate = false;
  bool _isGoogleLoading = false;

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole ?? AuthRole.seeker;

    _termsRecognizer = TapGestureRecognizer()..onTap = _onTermsTap;
    _privacyRecognizer = TapGestureRecognizer()..onTap = _onPrivacyTap;

    // Check URL or passed widget parameter for ?ref=...
    String? initialRef = widget.referralCode ??
        Uri.base.queryParameters['ref'] ??
        Uri.base.queryParameters['referralCode'];
    if ((initialRef == null || initialRef.isEmpty) && Uri.base.hasFragment) {
      try {
        final fragUri = Uri.parse(Uri.base.fragment);
        initialRef = fragUri.queryParameters['ref'] ??
            fragUri.queryParameters['referralCode'];
      } catch (_) {}
    }
    if (initialRef != null && initialRef.trim().isNotEmpty) {
      _activeReferralCode = initialRef.trim();
      // Silently auto-select role on page load based on referral code
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _autoSelectRoleFromReferralCode(_activeReferralCode!);
      });
    }
  }

  Future<void> _autoSelectRoleFromReferralCode(String code) async {
    try {
      final res =
          await ref.read(authRepositoryProvider).validateReferralCode(code);
      if (!mounted) return;
      if (res.isValid && res.program != null) {
        final prog = res.program!.toLowerCase();
        setState(() {
          if (prog == 'provider') {
            _role = AuthRole.provider;
          } else {
            _role = AuthRole.seeker;
          }
        });
      } else {
        setState(() {
          _role = AuthRole.seeker;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _role = AuthRole.seeker;
        });
      }
    }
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

  bool get _isFormValid {
    return _agreedToTerms;
  }

  /// Validates terms agreement and any active referral code before account creation.
  /// Returns `(ok, referralCode, referralSource)`.
  Future<(bool, String?, String?)> _validateTermsAndReferral() async {
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please agree to the Terms and Privacy Policy.'),
            backgroundColor: AppColors.warning,
            behavior: SnackBarBehavior.floating,
          ),
        );
      return (false, null, null);
    }

    if (_activeReferralCode == null || _activeReferralCode!.isEmpty) {
      return (true, null, null);
    }

    setState(() => _isValidatingOnCreate = true);
    ReferralValidationResponse validationRes;
    try {
      validationRes = await ref
          .read(authRepositoryProvider)
          .validateReferralCode(_activeReferralCode!);
    } catch (e) {
      validationRes = ReferralValidationResponse.invalid(
        message: 'Unable to validate referral code.',
      );
    } finally {
      if (mounted) {
        setState(() => _isValidatingOnCreate = false);
      }
    }

    if (!mounted) return (false, null, null);

    if (!validationRes.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Referral code is invalid'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return (false, null, null);
    }

    final expectedProgram = validationRes.program?.toLowerCase();
    final currentRoleString =
        _role == AuthRole.seeker ? 'seeker' : 'provider';
    if (expectedProgram != null && expectedProgram != currentRoleString) {
      final expectedName =
          expectedProgram == 'provider' ? 'Provider' : 'Seeker';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'This referral code is valid for $expectedName accounts only. Please select $expectedName to create your account.',
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return (false, null, null);
    }

    return (true, _activeReferralCode, 'link');
  }

  Future<void> _onCreate() async {
    if (!_formKey.currentState!.validate()) return;

    final (ok, referralCodeToSend, referralSourceToSend) =
        await _validateTermsAndReferral();
    if (!ok || !mounted) return;

    final roleString = _role == AuthRole.seeker
        ? AppConstants.roleSeeker
        : AppConstants.roleProvider;

    await ref
        .read(authViewmodelProvider.notifier)
        .register(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          role: roleString,
          referralCode: referralCodeToSend,
          referralSource: referralSourceToSend,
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
              // Email confirmation required — direct the user to check their inbox.
              context.push(
                AppRoutes.verifyEmail,
                extra: {
                  'email': _emailController.text.trim(),
                  'redirectTo': widget.redirectTo,
                  'initialRole': widget.initialRole,
                },
              );
            } else if (state.isAuthenticated) {
              // Email confirmation is disabled — user is signed in immediately.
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

  Future<void> _onGoogleSignUp() async {
    if (_isGoogleLoading) return;

    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please agree to the Terms and Privacy Policy.'),
            backgroundColor: AppColors.warning,
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    final (ok, referralCodeToSend, referralSourceToSend) =
        await _validateTermsAndReferral();
    if (!ok || !mounted) return;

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
            referralCode: referralCodeToSend,
            referralSource: referralSourceToSend,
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
        return;
      }

      if (state.isAuthenticated) {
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

  void _onTermsTap() {
    context.push(AppRoutes.termsOfService);
  }

  void _onPrivacyTap() {
    context.push(AppRoutes.privacyPolicy);
  }

  @override
  Widget build(BuildContext context) {
    final isAuthLoading = ref.watch(authViewmodelProvider).isLoading;
    final isLoading = isAuthLoading || _isValidatingOnCreate;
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
              const SizedBox(height: AppDimens.md),

              Text(
                'Create Account',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppDimens.xs),

              Text(
                isSeeker
                    ? 'Join and start connecting today.'
                    : 'Join and start offering your services.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppDimens.fontMd,
                ),
              ),
              const SizedBox(height: AppDimens.md),

              AuthRoleSelector(
                selectedRole: _role,
                onRoleChanged: (r) => setState(() => _role = r),
              ),
              const SizedBox(height: AppDimens.xl),

              Row(
                children: [
                  Expanded(
                    child: AuthTextField(
                      controller: _firstNameController,
                      label: 'First Name',
                      validator: (v) => Validators.name(v, 'First name'),
                    ),
                  ),
                  const SizedBox(width: AppDimens.md),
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
                  child: _PasswordToggleLabel(obscure: _obscurePassword),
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
                  child: _PasswordToggleLabel(obscure: _obscureConfirmPassword),
                ),
                validator: (v) => v != _passwordController.text
                    ? 'Passwords do not match'
                    : null,
              ),
              const SizedBox(height: AppDimens.md),

              // Terms checkbox
              Row(
                children: [
                  SizedBox(
                    width: AppDimens.iconSm + AppDimens.xs,
                    height: AppDimens.iconSm + AppDimens.xs,
                    child: Checkbox(
                      value: _agreedToTerms,
                      activeColor: AppColors.accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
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
              const SizedBox(height: AppDimens.lg),

              PrimaryButton(
                label: 'Create',
                isLoading: isLoading && !_isGoogleLoading,
                borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                height: AppDimens.buttonHeight + AppDimens.xs,
                onPressed: (!_isFormValid || isLoading || _isGoogleLoading)
                    ? () {}
                    : _onCreate,
                color: (!_isFormValid || isLoading || _isGoogleLoading)
                    ? AppColors.textGrey100
                    : AppColors.primary,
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
                      final extraParams = {
                        'redirectTo': widget.redirectTo,
                        'initialRole': widget.initialRole,
                      };
                      if (email.isNotEmpty) {
                        final encodedEmail = Uri.encodeComponent(email);
                        context.go(
                          '${RouteNames.login}?email=$encodedEmail',
                          extra: extraParams,
                        );
                      } else {
                        context.go(RouteNames.login, extra: extraParams);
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
    return SizedBox(
      width: 100,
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
