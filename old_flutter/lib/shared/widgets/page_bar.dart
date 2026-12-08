import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class PageBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;

  const PageBar({super.key, required this.title, this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppDimens.md,
      children: [
        if (onBack != null)
          IconButton(
            onPressed: () {
              onBack?.call();
            },
            icon: const Icon(Icons.arrow_back, size: AppDimens.iconLg),
            color: AppColors.textPrimary,
          ),
        Text(
          title,
          style: TextStyle(
            fontSize: AppDimens.fontXl2,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
