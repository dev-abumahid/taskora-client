import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;

  const StatusBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
  });

  factory StatusBadge.category(String label) {
    return StatusBadge(
      label: label,
      backgroundColor: const Color(0xFFFCFE99),
      textColor: Colors.black,
    );
  }

  factory StatusBadge.status(String label, {bool active = true}) {
    return StatusBadge(
      label: label,
      backgroundColor: active
          ? AppColors.primaryLight
          : const Color(0xFFF3F4F6),
      textColor: active ? AppColors.primary : AppColors.textSecondary,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.sm,
        vertical: AppDimens.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.accentLight,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: AppDimens.fontSm,
          fontWeight: FontWeight.w600,
          color: textColor ?? AppColors.accent,
        ),
      ),
    );
  }
}
