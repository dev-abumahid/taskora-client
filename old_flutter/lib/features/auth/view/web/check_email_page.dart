import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_background.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_card.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class CheckEmailPage extends StatelessWidget {
  final String email;

  const CheckEmailPage({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return AuthBackground(
      child: AuthCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Logo
            Image.asset(
              'assets/logos/taskora_logo_icon_figma.png',
              fit: BoxFit.contain,
              width: 100,
            ),
            const SizedBox(height: AppDimens.md),

            Text(
              'Reset Password',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimens.xs),

            const Text(
              "Enter your email and we'll send you a reset link.",
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppDimens.fontMd,
              ),
              textAlign: TextAlign.center,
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
              'Check your email',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimens.sm),

            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppDimens.fontMd,
                ),
                children: [
                  const TextSpan(text: 'We sent a password reset link to '),
                  TextSpan(
                    text: email.isEmpty ? 'your inbox' : email,
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.xl),

            PrimaryButton(
              label: 'Try a different mail',
              isOutlined: true,
              borderRadius: BorderRadius.circular(AppDimens.radiusFull),
              height: AppDimens.buttonHeight + AppDimens.xs,
              borderSide: const BorderSide(color: AppColors.divider),
              textColor: AppColors.textPrimary,
              onPressed: () => context.go(RouteNames.forgotPassword),
            ),
          ],
        ),
      ),
    );
  }
}
