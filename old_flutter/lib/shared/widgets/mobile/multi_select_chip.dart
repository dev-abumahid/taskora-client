import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class MultiSelectChip extends StatelessWidget {
  final String? label;
  final bool? isRequired;
  final List<String> options;
  final List<String> selectedValues;
  final ValueChanged<List<String>> onSelectionChanged;
  final String? errorText;

  const MultiSelectChip({
    super.key,
    this.label,
    this.isRequired,
    required this.options,
    required this.selectedValues,
    required this.onSelectionChanged,
    this.errorText,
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
                    style: const TextStyle(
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
        Wrap(
          spacing: AppDimens.sm,
          alignment: WrapAlignment.start,
          children: options.map((option) {
            final isSelected = selectedValues.contains(option.toLowerCase());
            return FilterChip(
              label: Text(_formatLabel(option)),
              selected: isSelected,
              onSelected: (selected) {
                final newList = List<String>.from(selectedValues);
                final value = option.toLowerCase();
                if (selected) {
                  if (!newList.contains(value)) {
                    newList.add(value);
                  }
                } else {
                  newList.remove(value);
                }
                onSelectionChanged(newList);
              },
              selectedColor: AppColors.primary.withOpacity(0.1),
              checkmarkColor: AppColors.primary,
              showCheckmark: true,
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                fontSize: AppDimens.fontSmMd,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.cardBorder,
                ),
              ),
            );
          }).toList(),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0, left: 12.0),
            child: Text(
              errorText!,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
      ],
    );
  }

  String _formatLabel(String text) {
    if (text.isEmpty) return text;
    final formatted = text.replaceAll('_', ' ');
    return formatted[0].toUpperCase() + formatted.substring(1).toLowerCase();
  }
}
