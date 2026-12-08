import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class VerificationStatusNotice extends StatelessWidget {
  final String title;
  final String message;
  final String status;

  const VerificationStatusNotice({
    super.key,
    required this.title,
    required this.message,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();

    Color backgroundColor;
    Color iconColor;
    Color textColor;
    IconData icon;

    // UI related logic handled inside the widget
    if (s == 'approved' || s == 'verified') {
      backgroundColor = const Color(0xFFE6F4EA);
      iconColor = const Color(0xFF34A853);
      textColor = const Color(0xFF1B5E20);
      icon = Icons.verified_outlined;
    } else if (s == 'rejected' || s == 'failed') {
      backgroundColor = const Color(0xFFFFF0F0);
      iconColor = Colors.red;
      textColor = const Color(0xFFB71C1C);
      icon = Icons.error_outline_rounded;
    } else if (s == 'submitted' || s == 'under_review') {
      backgroundColor = const Color(0xFFE3F2FD);
      iconColor = AppColors.primary;
      textColor = const Color(0xFF0D47A1);
      icon = Icons.hourglass_top_rounded;
    } else {
      // Pending / Default
      backgroundColor = const Color(0xFFFFF3CD);
      iconColor = const Color(0xFF996600);
      textColor = const Color(0xFF996600);
      icon = Icons.info_outline;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.md),
      margin: const EdgeInsets.only(bottom: AppDimens.lg),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: iconColor.withOpacity(0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: AppDimens.iconLg),
          const SizedBox(width: AppDimens.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: AppDimens.fontLg,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: AppDimens.xs),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: AppDimens.fontSmMd,
                    color: textColor.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
