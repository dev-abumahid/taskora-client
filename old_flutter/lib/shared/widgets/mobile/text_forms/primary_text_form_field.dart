import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class PrimaryTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final bool? isRequired;
  final bool? enable;
  final bool readOnly;
  final String? label;
  final TextStyle? labelStyle;
  final String? hint;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final Function(String)? onFiledSubmitted;
  final VoidCallback? onTap;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final int maxLines;
  final int minLines;
  final int? maxCharacters;
  final Color? fillColor;
  final List<TextInputFormatter>? inputFormatters;

  const PrimaryTextFormField({
    super.key,
    required this.controller,
    this.isRequired,
    this.enable,
    this.readOnly = false,
    this.label,
    this.labelStyle,
    this.hint,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.onChanged,
    this.onFiledSubmitted,
    this.onTap,
    this.suffixIcon,
    this.prefixIcon,
    this.maxLines = 1,
    this.minLines = 1,
    this.maxCharacters,
    this.fillColor,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    label!,
                    style:
                        labelStyle ??
                        const TextStyle(
                          fontSize: AppDimens.fontLg,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                  ),
                  if (isRequired ?? false)
                    const Text(" *", style: TextStyle(color: AppColors.error)),
                ],
              ),
              const SizedBox(height: 6),
            ],
          ),
        TextFormField(
          controller: controller,
          enabled: enable,
          readOnly: readOnly,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          maxLines: maxLines,
          minLines: minLines,
          onChanged: onChanged,
          onFieldSubmitted: onFiledSubmitted,
          onTap: onTap,
          inputFormatters: inputFormatters,
          maxLength: maxCharacters,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: suffixIcon,
            prefixIcon: prefixIcon,
            fillColor: fillColor,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 13,
              horizontal: 10,
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.primaryLight),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.error),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.error, width: 1.5),
              borderRadius: BorderRadius.circular(8),
            ),
            disabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.primaryLight),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }
}
