import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class CustomInputBox extends StatefulWidget {
  final String? hintText;
  final String? labelText;
  final double? labelTextSize;
  final Color? labelTextColor;
  final FontWeight? labelFontWeight;
  final String? errorText;
  final String? iconPath;
  final IconData? postIconPath;
  final VoidCallback? onPostIconTap;
  final String? regex;
  final int maxLines;
  final int? maxCharacters;
  final bool isRequired;
  final VoidCallback? onTap;
  final Function(String)? onChanged;
  final Color backgroundColor;
  final Color foregroundColor;
  final double borderRadius;
  final BorderSide? border;
  final EdgeInsetsGeometry padding;
  final TextEditingController controller;
  final Function(String)? onDone;
  final bool enabled;
  final bool obscureText;
  final double fontSize;
  final bool isEditMode;
  final TextInputType keyboardType;

  const CustomInputBox({
    super.key,
    this.labelText,
    this.labelTextSize,
    this.labelTextColor,
    this.labelFontWeight,
    this.hintText = "Hint text",
    this.errorText,
    this.iconPath,
    this.postIconPath,
    this.onPostIconTap,
    this.regex,
    this.maxLines = 1,
    this.maxCharacters,
    this.onTap,
    this.onChanged,
    this.backgroundColor = AppColors.surface,
    this.foregroundColor = AppColors.textSecondary,
    this.borderRadius = 5.0,
    this.isRequired = false,
    this.border = BorderSide.none,
    this.onDone,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppDimens.sm,
      vertical: AppDimens.sm,
    ),
    required this.controller,
    this.enabled = true,
    this.obscureText = false,
    this.fontSize = AppDimens.fontSm,
    this.isEditMode = false,
    this.keyboardType = TextInputType.text,
  });

  @override
  State<CustomInputBox> createState() => _CustomInputBoxState();
}

class _CustomInputBoxState extends State<CustomInputBox> {
  late String? _errorText;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
    _errorText = widget.errorText;
  }

  @override
  void didUpdateWidget(CustomInputBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorText != oldWidget.errorText) {
      _errorText = widget.errorText;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final IconData? effectivePostIcon = !widget.enabled
        ? Icons.lock
        : widget.postIconPath;

    return LabelledWidget(
      label: widget.labelText,
      errorText: _errorText,
      isRequired: widget.isRequired,
      color: widget.enabled ? widget.backgroundColor : const Color(0xFFE8E8E8),
      labelFontSize: widget.labelTextSize,
      labelColor: widget.labelTextColor,
      labelFontWeight: widget.labelFontWeight,
      borderRadius: widget.borderRadius,
      border:
          widget.border ??
          BorderSide(
            color: _focusNode.hasFocus
                ? AppColors.primary
                : AppColors.cardBorder,
            width: 1,
          ),
      padding: widget.padding,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Row(
          children: [
            if (widget.iconPath != null) ...[
              ReusableSvgImage(
                assetPath: widget.iconPath!,
                width: AppDimens.iconSm,
                height: AppDimens.iconSm,
                color: widget.foregroundColor,
              ),
              const SizedBox(width: AppDimens.md),
            ],

            Expanded(
              child: TextField(
                focusNode: _focusNode,
                maxLines: widget.maxLines,
                controller: widget.controller,
                obscureText: widget.obscureText,
                keyboardType: widget.keyboardType,
                maxLength: widget.maxCharacters,
                onSubmitted: (value) {
                  setState(() {
                    if (value.isEmpty && widget.isRequired) {
                      _errorText = "This field cannot be empty";
                    }
                  });
                  if (widget.onDone != null) {
                    widget.onDone!(value);
                  }
                },
                inputFormatters: widget.regex != null
                    ? [FilteringTextInputFormatter.allow(RegExp(widget.regex!))]
                    : [],
                onChanged: (value) {
                  setState(() {
                    if (widget.onChanged != null) {
                      widget.onChanged!(value);
                    }
                    if (value.isNotEmpty && _errorText != null) {
                      _errorText = null;
                    }
                  });
                },
                enabled: widget.enabled,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  hintText: widget.hintText,
                  hintStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: widget.enabled
                        ? widget.foregroundColor
                        : widget.foregroundColor.withValues(alpha: 0.6),
                    fontSize: widget.fontSize,
                  ),
                  fillColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                ),

                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: widget.enabled
                      ? widget.foregroundColor
                      : widget.foregroundColor.withValues(alpha: 0.6),
                  fontSize: widget.fontSize,
                ),
              ),
            ),

            if (effectivePostIcon != null) ...[
              const SizedBox(width: AppDimens.smMd),
              GestureDetector(
                onTap: widget.onPostIconTap,
                child: Icon(
                  effectivePostIcon,
                  size: AppDimens.iconSm,
                  color: widget.foregroundColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
