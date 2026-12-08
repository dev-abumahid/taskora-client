import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class NavigationTile extends StatelessWidget {
  final String title;
  final Color? titleColor;
  final VoidCallback onTap;
  final bool enabled;

  const NavigationTile({
    super.key,
    required this.title,
    this.titleColor,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.md),
      child: InkWell(
        onTap: (enabled) ? onTap : null,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.md,
            vertical: AppDimens.mdLg,
          ),
          decoration: BoxDecoration(
            color: enabled ? AppColors.surface : const Color(0xFFF2F4F7),
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            border: Border.all(
              color: enabled ? AppColors.cardBorder : const Color(0xFFEAECF0),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: AppDimens.fontLg,
                    fontWeight: FontWeight.w600,
                    color: enabled
                        ? (titleColor ?? AppColors.textPrimary)
                        : const Color(0xFF98A2B3),
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: enabled
                    ? AppColors.textSecondary
                    : const Color(0xFFD0D5DD),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
