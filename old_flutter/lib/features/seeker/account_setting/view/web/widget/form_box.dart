import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class FormBox extends StatelessWidget {
  final String title;
  final Widget child;

  const FormBox({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      constraints: const BoxConstraints(maxWidth: 700),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        boxShadow: const [
          BoxShadow(
            color: Color(0x407E7E7E),
            offset: Offset(0, 0),
            blurRadius: 9.2,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: AppDimens.fontXl2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDimens.md),
          Divider(color: AppColors.cardBorder, thickness: 1),
          const SizedBox(height: AppDimens.md),
          child,
          const SizedBox(height: AppDimens.md),
        ],
      ),
    );
  }
}
