import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.lg,
            vertical: AppDimens.xl,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Logo
              Image.asset(
                "assets/logos/app_icon_white.png",
                width: 60,
                height: 60,
              ),
              const SizedBox(height: AppDimens.md),
              Image.asset(
                "assets/logos/taskora_logo_white_icon.png",
                height: 50,
              ),
              const SizedBox(height: AppDimens.xs),
              const Text(
                'Get things done, in your way.',
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: Colors.white70,
                ),
              ),
              const Spacer(),

              // Buttons
              PrimaryButton(
                label: 'Get Started',
                onPressed: () => context.push(RouteNames.register),
                color: Colors.white,
                textColor: AppColors.primary,
                borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                height: AppDimens.buttonHeight + AppDimens.xs,
              ),
              const SizedBox(height: AppDimens.md),
              OutlinedButton(
                onPressed: () => context.push(RouteNames.login),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white),
                  minimumSize: const Size.fromHeight(
                    AppDimens.buttonHeight + AppDimens.xs,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                  ),
                ),
                child: const Text(
                  'I already have an account',
                  style: TextStyle(
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
