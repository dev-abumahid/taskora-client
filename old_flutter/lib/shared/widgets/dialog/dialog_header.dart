import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class DialogHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? subWidget;
  final bool showClose;
  final bool showTitle;
  final bool showSubtitle;
  final bool showDivider;
  const DialogHeader({
    super.key,
    this.title = "Sample Header",
    this.subtitle = "Sample description",
    this.subWidget,
    this.showClose = true,
    this.showTitle = true,
    this.showSubtitle = false,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppDimens.sm,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (showTitle)
              Text(
                title,
                style: TextStyle(
                  fontSize: AppDimens.fontXl,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            const Spacer(),
            if (showClose)
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: AppColors.error),
              ),
          ],
        ),
        if (subWidget != null)
          subWidget!
        else if (showSubtitle)
          Text(
            subtitle,
            style: TextStyle(
              fontSize: AppDimens.fontLg,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
        if (showDivider) Divider(thickness: 1, color: AppColors.cardBorder),
      ],
    );
  }
}
