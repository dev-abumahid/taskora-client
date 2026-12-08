import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../app/theme/app_colors.dart';

class SectionHeadline extends StatelessWidget {
  const SectionHeadline({
    super.key,
    required this.title,
    this.actionText = 'See all',
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  final String title;
  final String actionText;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: AppColors.textPrimary,
              fontStyle: FontStyle.normal,
            ),
          ),
          if (onTap != null)
            InkWell(
              onTap: onTap,
              child: Text(
                actionText,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w400,
                  fontSize: 15,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.normal,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
