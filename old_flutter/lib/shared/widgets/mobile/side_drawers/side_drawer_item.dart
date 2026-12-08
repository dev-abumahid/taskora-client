import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class SideDrawerItem extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;
  final Color iconColor;
  final Color textColor;

  const SideDrawerItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor = AppColors.primary,
    this.textColor = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ReusableSvgImage(
        assetPath: icon,
        color: iconColor,
        width: 20,
        height: 20,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: AppDimens.fontMd,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppDimens.lg),
      horizontalTitleGap: AppDimens.md,
    );
  }
}
