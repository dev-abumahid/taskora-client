import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class LabelledWidget extends StatelessWidget {
  final String? label;
  final String? errorText;
  final Color? labelColor;
  final double? labelFontSize;
  final FontWeight? labelFontWeight;
  final double labelSpacing;
  final Widget child;
  final bool isRequired;
  final BorderSide? border;
  final double borderRadius;
  final Color? color;
  final EdgeInsetsGeometry padding;

  const LabelledWidget({
    super.key,
    this.label,
    this.errorText,
    this.labelFontSize = AppDimens.fontSm,
    this.labelFontWeight,
    this.labelSpacing = AppDimens.sm,
    required this.child,
    this.isRequired = false,
    this.labelColor = AppColors.textPrimary,
    this.border = BorderSide.none,
    this.borderRadius = 5,
    this.color,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final container = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: (errorText != null && errorText!.isNotEmpty)
            ? Border.all(color: const Color(0xFFE62F2F))
            : border != null
            ? border == BorderSide.none
                  ? null
                  : Border.fromBorderSide(border!)
            : null,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: child,
    );

    /// 🔥 If no label → return only container (no Column!)
    if (label == null || label!.isEmpty) {
      return container;
    }

    final baseTextStyle = Theme.of(context).textTheme.bodyMedium!.copyWith(
      fontSize: labelFontSize,
      fontWeight: labelFontWeight,
      color: labelColor,
    );

    /// Normal form mode
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Using Text.rich allows label + asterisk to flow as a single wrapped block
        Text.rich(
          TextSpan(
            text: label!,
            style: baseTextStyle,
            children: [
              if (isRequired)
                const TextSpan(
                  text: " *",
                  style: TextStyle(
                    color: Color(0xFFE62F2F),
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          softWrap: true,
        ),

        if (errorText != null && errorText!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: AppDimens.fontSm,
              color: const Color(0xFFE62F2F),
            ),
          ),
        ],

        const SizedBox(height: AppDimens.sm),

        container,
      ],
    );
  }
}
