import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? color;
  final Color? textColor;
  final double? width;
  final double? height;
  final IconData? prefixIcon;
  final Widget? prefixIconWidget;
  final IconData? postIcon;
  final FontWeight? fontWeight;
  final double? fontSize;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool isOutlined;
  final BorderSide? borderSide;
  final String? fontFamily;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.color,
    this.textColor,
    this.width = double.infinity,
    this.height,
    this.prefixIcon,
    this.prefixIconWidget,
    this.postIcon,
    this.fontWeight,
    this.fontSize,
    this.fontFamily,
    this.borderRadius,
    this.padding,
    this.isOutlined = false,
    this.borderSide,
  });

  @override
  Widget build(BuildContext context) {
    final shape = borderRadius != null
        ? RoundedRectangleBorder(borderRadius: borderRadius!)
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          );

    final effectivePadding =
        padding ??
        const EdgeInsets.symmetric(
          horizontal: AppDimens.lg,
          vertical: AppDimens.smMd,
        );
    final effectiveMinimumSize = width == null
        ? (height != null ? Size(0, height!) : Size.zero)
        : (height != null ? Size.fromHeight(height!) : null);

    final ButtonStyle style;
    if (isOutlined) {
      style = OutlinedButton.styleFrom(
        foregroundColor: textColor ?? AppColors.primaryNew,
        padding: effectivePadding,
        minimumSize: effectiveMinimumSize,
        side:
            borderSide ?? BorderSide(color: textColor ?? AppColors.primaryNew),
        shape: shape,
      );
    } else {
      style = ElevatedButton.styleFrom(
        backgroundColor: color ?? AppColors.primaryNew,
        foregroundColor: textColor ?? Colors.white,
        disabledBackgroundColor: isLoading
            ? (color ?? AppColors.primaryNew).withValues(alpha: 0.78)
            : null,
        disabledForegroundColor: isLoading ? (textColor ?? Colors.white) : null,
        padding: effectivePadding,
        minimumSize: effectiveMinimumSize,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: shape,
      );
    }

    Widget content;
    if (isLoading) {
      final indicatorSize = (height != null && height! < 40) ? 18.0 : 22.0;
      content = SizedBox(
        width: indicatorSize,
        height: indicatorSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: isOutlined
              ? (textColor ?? AppColors.primaryNew)
              : Colors.white,
        ),
      );
    } else if (prefixIcon != null ||
        prefixIconWidget != null ||
        postIcon != null) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (prefixIcon != null || prefixIconWidget != null) ...[
            prefixIconWidget ?? Icon(prefixIcon, size: AppDimens.iconMd),
            if (label.isNotEmpty) const SizedBox(width: AppDimens.xs),
          ],
          if (label.isNotEmpty)
            Text(
              label,
              style: TextStyle(
                fontWeight: fontWeight,
                fontSize: fontSize,
                fontFamily: fontFamily,
              ),
            ),
          if (postIcon != null) ...[
            if (label.isNotEmpty) const SizedBox(width: AppDimens.xs),
            Icon(postIcon, size: AppDimens.iconMd),
          ],
        ],
      );
    } else {
      content = Text(
        label,
        style: TextStyle(
          fontWeight: fontWeight,
          fontSize: fontSize,
          fontFamily: fontFamily,
        ),
      );
    }

    return SelectionContainer.disabled(
      child: MouseRegion(
        cursor: (onPressed != null && !isLoading)
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: SizedBox(
          width: width,
          child: isOutlined
              ? OutlinedButton(
                  onPressed: isLoading ? null : onPressed,
                  style: style,
                  child: content,
                )
              : ElevatedButton(
                  onPressed: isLoading ? null : onPressed,
                  style: style,
                  child: content,
                ),
        ),
      ),
    );
  }
}
