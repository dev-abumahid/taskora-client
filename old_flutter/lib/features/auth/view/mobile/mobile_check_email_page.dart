import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class MobileCheckEmailPage extends StatelessWidget {
  final String email;

  const MobileCheckEmailPage({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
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
        child: Padding(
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
                'Check your email',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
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
                    const TextSpan(text: 'We sent a password reset link to '),
                    TextSpan(
                      text: email.isNotEmpty ? email : 'your email',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.xl2),

              PrimaryButton(
                label: 'Try a different mail',
                isOutlined: true,
                textColor: AppColors.textPrimary,
                borderSide: const BorderSide(color: AppColors.cardBorder),
                borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                height: AppDimens.buttonHeight + AppDimens.xs,
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.push(RouteNames.forgotPassword);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
