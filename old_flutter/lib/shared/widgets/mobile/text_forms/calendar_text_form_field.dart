import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';

class CalendarTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final bool? isRequired;
  final bool? enable;
  final String? label;
  final TextStyle? labelStyle;
  final String? hint;
  final String? Function(String?)? validator;
  final ValueChanged<DateTime>? onDateSelected;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const CalendarTextFormField({
    super.key,
    required this.controller,
    this.isRequired,
    this.enable,
    this.label,
    this.labelStyle,
    this.hint,
    this.validator,
    this.onDateSelected,
    this.firstDate,
    this.lastDate,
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
                        TextStyle(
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
          readOnly: true,
          onTap: () async {
            if (enable == false) return;

            final DateTime effectiveFirstDate = firstDate ?? DateTime(1900);
            final DateTime effectiveLastDate =
                lastDate ??
                subtractYears(DateTime.now(), AppConstants.defaultLegalAgeYear);

            DateTime? parsedDate;

            // 1. Try parsing the existing text field value
            if (controller.text.isNotEmpty) {
              // Splits by '-' or '/' dynamically
              final parts = controller.text.split(RegExp(r'[-/]'));
              if (parts.length == 3) {
                final day = int.tryParse(parts[0]);
                final month = int.tryParse(parts[1]);
                final year = int.tryParse(parts[2]);
                if (day != null && month != null && year != null) {
                  try {
                    parsedDate = DateTime(year, month, day);
                  } catch (_) {
                    parsedDate = null;
                  }
                }
              }
            }

            // 2. Fallback strategy: ensure initialDate strictly respects firstDate <= initialDate <= lastDate
            DateTime initialDate = parsedDate ?? effectiveLastDate;

            if (initialDate.isBefore(effectiveFirstDate)) {
              initialDate = effectiveFirstDate;
            } else if (initialDate.isAfter(effectiveLastDate)) {
              initialDate = effectiveLastDate;
            }

            final DateTime? pickedDate = await showDatePicker(
              context: context,
              initialDate: initialDate,
              firstDate: effectiveFirstDate,
              lastDate: effectiveLastDate,
            );

            if (pickedDate != null) {
              controller.text =
                  "${pickedDate.day.toString().padLeft(2, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.year}";
              onDateSelected?.call(pickedDate);
            }
          },
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: const Icon(
              Icons.calendar_month,
              color: AppColors.inputFieldForegroundColor,
              size: AppDimens.iconSm,
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 13,
              horizontal: 10,
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.primaryLight),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.primary),
              borderRadius: BorderRadius.circular(8),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.error),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.error),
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
