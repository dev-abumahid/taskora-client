import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';

class CustomTabItem extends StatelessWidget {
  const CustomTabItem({
    super.key,
    required this.text,
    this.isSelected = false,
    this.color,
    this.onTap,
  });

  final String text;
  final bool isSelected;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = color;
    final hasCustomColor = activeColor != null;
    final isBrightColor =
        hasCustomColor && activeColor.computeLuminance() > 0.45;

    final Color? bgColor;
    final Color borderColor;
    final Color textColor;

    if (hasCustomColor) {
      final readableAccent = isBrightColor
          ? Color.lerp(activeColor, Colors.black, 0.35)!
          : activeColor;
      bgColor = isSelected ? activeColor : activeColor.withValues(alpha: 0.1);
      borderColor = isSelected
          ? activeColor
          : activeColor.withValues(alpha: 0.65);
      textColor = isSelected
          ? (isBrightColor ? AppColors.textPrimary : AppColors.textWhite)
          : readableAccent;
    } else {
      bgColor = isSelected ? AppColors.primary : null;
      borderColor = isSelected ? AppColors.primary : AppColors.textSecondary;
      textColor = isSelected ? AppColors.textWhite : AppColors.textSecondary;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(76),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(76),
          border: Border.all(width: isSelected ? 1.4 : 1, color: borderColor),
          color: bgColor,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
            color: textColor,
            fontStyle: FontStyle.normal,
          ),
        ),
      ),
    );
  }
}
