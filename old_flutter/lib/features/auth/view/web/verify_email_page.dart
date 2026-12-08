import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_background.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_card.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_role_selector.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class VerifyEmailPage extends ConsumerStatefulWidget {
  final String email;
  final String? redirectTo;
  final AuthRole? initialRole;

  const VerifyEmailPage({
    super.key,
    required this.email,
    this.redirectTo,
    this.initialRole,
  });

  @override
  ConsumerState<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends ConsumerState<VerifyEmailPage> {
  static const int _cooldownSeconds = 60;
  int _remaining = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _resend() async {
    if (_remaining > 0) return;
    await ref
        .read(authViewmodelProvider.notifier)
        .resendConfirmation(email: widget.email);
    if (!mounted) return;

    ref
        .read(authViewmodelProvider)
        .whenOrNull(
          data: (s) {
            if (s.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(s.errorMessage!),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Verification email resent. Check your inbox.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
              _startCooldown();
            }
          },
        );
  }

  void _startCooldown() {
    setState(() => _remaining = _cooldownSeconds);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _remaining--;
        if (_remaining <= 0) t.cancel();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authViewmodelProvider).isLoading;
    return AuthBackground(
      child: AuthCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _AuthLogo(),
            const SizedBox(height: AppDimens.md),

            Text(
              'Verify Your Email',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimens.xs),

            const Text(
              "We're almost there!",
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppDimens.fontMd,
              ),
            ),
            const SizedBox(height: AppDimens.xl),

            // Mail icon inside accent circle
            Container(
              width: AppDimens.iconXxl + AppDimens.xl,
              height: AppDimens.iconXxl + AppDimens.xl,
              decoration: const BoxDecoration(
                color: AppColors.accentLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mail_outline_rounded,
                color: AppColors.accent,
                size: AppDimens.iconXxl,
              ),
            ),
            const SizedBox(height: AppDimens.lg),

            Text(
              'Check your inbox',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimens.sm),

            const Text(
              "We've sent a verification link to your email address. Click the link to activate your account and get started.",
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppDimens.fontMd,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.md),

            Column(
              children: [
                const Text(
                  "Didn't receive the email? Check your spam folder",
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppDimens.fontMd,
                  ),
                  textAlign: TextAlign.center,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'or ',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppDimens.fontMd,
                      ),
                    ),
                    GestureDetector(
                      onTap: isLoading || _remaining > 0 ? null : _resend,
                      child: Text(
                        _remaining > 0
                            ? 'resend in ${_remaining}s'
                            : 'resend the verification email',
                        style: TextStyle(
                          color: _remaining > 0
                              ? AppColors.textHint
                              : AppColors.accent,
                          fontWeight: FontWeight.w500,
                          fontSize: AppDimens.fontMd,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppDimens.xl),

            PrimaryButton(
              label: 'Back to login',
              isOutlined: true,
              borderRadius: BorderRadius.circular(AppDimens.radiusFull),
              height: AppDimens.buttonHeight + AppDimens.xs,
              borderSide: const BorderSide(color: AppColors.divider),
              textColor: AppColors.textPrimary,
              onPressed: () => context.go(
                AppRoutes.login,
                extra: {
                  'redirectTo': widget.redirectTo,
                  'initialRole': widget.initialRole,
                },
              ),
            ),
          ],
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
