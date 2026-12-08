import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class CtaSection extends StatelessWidget {
  const CtaSection({
    super.key,
    this.primaryLabel = 'Request a Service',
    required this.onPrimaryPressed,
    this.showSecondaryButton = true,
    this.onSecondaryPressed,
  });

  final String primaryLabel;
  final VoidCallback onPrimaryPressed;
  final bool showSecondaryButton;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: (isMobileOrTablet)
            ? AppDimens.md
            : AppDimens.landingHPadding,
        vertical: (isMobileOrTablet) ? AppDimens.lg : AppDimens.sectionSpacing,
      ),
      decoration: const BoxDecoration(color: AppColors.primary),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Column(
            children: [
              RichText(
                textAlign: TextAlign.center,
                text: const TextSpan(
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700),
                  children: [
                    TextSpan(
                      text: 'Ready to ',
                      style: TextStyle(color: AppColors.textWhite),
                    ),
                    TextSpan(
                      text: 'get started?',
                      style: TextStyle(color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.smMd),
              Text(
                'Post your task and connect with trusted local professionals',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppDimens.fontLg,
                  color: Colors.white.withValues(alpha: 0.85),
                  height: 1.6,
                ),
              ),
              const SizedBox(height: AppDimens.xl),

              Flex(
                direction: isMobileOrTablet ? Axis.vertical : Axis.horizontal,
                mainAxisAlignment: isMobileOrTablet
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.center,
                crossAxisAlignment: isMobileOrTablet
                    ? CrossAxisAlignment.stretch
                    : CrossAxisAlignment.center,
                children: [
                  // Primary CTA
                  PrimaryButton(
                    label: primaryLabel,
                    onPressed: onPrimaryPressed,
                    color: const Color(0xFFFCFE99),
                    textColor: AppColors.textPrimary,
                    postIcon: Icons.chevron_right,
                    width: isMobileOrTablet
                        ? double.infinity
                        : null, // Stretches on mobile, naturally wraps on desktop
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.xl,
                      vertical: AppDimens.md,
                    ),
                  ),
                  if (showSecondaryButton) ...[
                    // Contextual spacer based on the layout layout flow axis direction
                    isMobileOrTablet
                        ? const SizedBox(height: AppDimens.md)
                        : const SizedBox(width: AppDimens.md),

                    // Secondary CTA
                    PrimaryButton(
                      label: 'Become a provider',
                      onPressed: onSecondaryPressed ?? () {},
                      isOutlined: true,
                      textColor: AppColors.textWhite,
                      borderSide: const BorderSide(color: AppColors.textWhite),
                      width: isMobileOrTablet
                          ? double.infinity
                          : null, // Stretches on mobile, naturally wraps on desktop
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.xl,
                        vertical: AppDimens.md,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
