import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class SendMessageButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onPressed;

  const SendMessageButton({
    super.key,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      child: GestureDetector(
        onTap: enabled ? onPressed : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: enabled ? AppColors.primary : const Color(0xFFF2F2F2),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            spacing: 8,
            children: [
              Text(
                "Send",
                style: TextStyle(
                  color: enabled ? Colors.white : AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                  fontSize: AppDimens.fontLg,
                ),
              ),
              ReusableSvgImage(
                assetPath: "assets/icons/send_icon.svg",
                color: enabled ? Colors.white : AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
