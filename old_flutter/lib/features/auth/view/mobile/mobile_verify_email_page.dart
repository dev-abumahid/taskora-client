import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class MobileVerifyEmailPage extends ConsumerStatefulWidget {
  final String email;

  const MobileVerifyEmailPage({super.key, required this.email});

  @override
  ConsumerState<MobileVerifyEmailPage> createState() =>
      _MobileVerifyEmailPageState();
}

class _MobileVerifyEmailPageState extends ConsumerState<MobileVerifyEmailPage> {
  Future<void> _resendVerification() async {
    await ref
        .read(authViewmodelProvider.notifier)
        .resendConfirmation(email: widget.email);

    if (!mounted) return;

    final state = ref.read(authViewmodelProvider).asData?.value;
    if (state != null && state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.errorMessage!),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification email resent successfully.'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authViewmodelProvider).isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.go(RouteNames.login),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.lg),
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

              // Email icon circle
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mail_outline,
                  color: AppColors.primary,
                  size: 32,
                ),
              ),
              const SizedBox(height: AppDimens.lg),

              Text(
                'Check your email',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppDimens.sm),

              const Text(
                "We've sent a verification link to your email address. Click the link to activate your account and get started.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppDimens.fontMd,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppDimens.xl),

              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppDimens.fontMd,
                    height: 1.5,
                  ),
                  children: [
                    const TextSpan(
                      text:
                          "Didn't receive the email? Check your spam folder or ",
                    ),
                    WidgetSpan(
                      child: GestureDetector(
                        onTap: isLoading ? null : _resendVerification,
                        child: Text(
                          'resend the verification email',
                          style: TextStyle(
                            color: isLoading
                                ? AppColors.textSecondary
                                : AppColors.accent,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.accent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.xl2),

              PrimaryButton(
                label: 'Back to login',
                isOutlined: true,
                textColor: AppColors.textPrimary,
                borderSide: const BorderSide(color: AppColors.cardBorder),
                borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                height: AppDimens.buttonHeight + AppDimens.xs,
                onPressed: () => context.go(RouteNames.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
