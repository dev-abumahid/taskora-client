import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class CompanyLogo extends StatelessWidget {
  final bool isTransparent;
  final double? fontSize;
  final double? iconSize;

  /// When true, the text logo renders in dark/black instead of white.
  final bool isTextBlack;
  final Color? color;

  const CompanyLogo({
    super.key,
    this.isTransparent = false,
    this.fontSize,
    this.iconSize,
    this.color,
    this.isTextBlack = false,
  });

  @override
  Widget build(BuildContext context) {
    if (AppConstants.companyLogoPath.isNotEmpty) {
      if (AppConstants.companyLogoPath.endsWith('.svg')) {
        return SvgPicture.asset(
          AppConstants.companyLogoPath,
          height: iconSize,
          fit: BoxFit.contain,
          color: color ?? AppColors.primaryNew,
        );
      }
      return Image.asset(
        AppConstants.companyLogoPath,
        height: iconSize,
        fit: BoxFit.contain,
      );
    }

    return _buildIconAndName();
  }

  Widget _buildIconAndName() {
    final textColor = isTextBlack ? AppColors.textPrimary : AppColors.textWhite;
    final double resolvedIconSize = iconSize ?? 28;
    final double resolvedFontSize = fontSize ?? AppDimens.fontXl3;

    final Widget iconWidget;
    if (AppConstants.companyIconPath.isNotEmpty) {
      iconWidget = SvgPicture.asset(
        AppConstants.companyIconPath,
        width: resolvedIconSize,
        height: resolvedIconSize,
        colorFilter: ColorFilter.mode(
          isTextBlack ? AppColors.primary : AppColors.textWhite,
          BlendMode.srcIn,
        ),
      );
    } else {
      // Default built-in icon — bolt represents speed & getting things done
      iconWidget = Icon(
        Icons.bolt_rounded,
        size: resolvedIconSize,
        color: isTextBlack ? AppColors.primary : AppColors.textWhite,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        iconWidget,
        const SizedBox(width: 4),
        Text(
          AppConstants.companyName,
          style: TextStyle(
            fontSize: resolvedFontSize,
            fontWeight: FontWeight.w800,
            color: textColor,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
