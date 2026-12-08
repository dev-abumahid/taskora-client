import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/dropdown_text_form_field.dart';

class MultiSelectFormField<T> extends StatelessWidget {
  final String label;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final List<T> selectedItems;
  final Function(T) onAdd;
  final Function(T) onRemove;
  final String Function(T) itemLabel;
  final bool isRequired;

  const MultiSelectFormField({
    super.key,
    required this.label,
    required this.hint,
    required this.items,
    required this.selectedItems,
    required this.onAdd,
    required this.onRemove,
    required this.itemLabel,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownTextFormField<T>(
          label: label,
          hint: hint,
          isRequired: isRequired,
          items: items,
          onChanged: (value) {
            if (value != null) {
              onAdd(value);
            }
          },
        ),
        if (selectedItems.isNotEmpty) ...[
          const SizedBox(height: AppDimens.sm),
          Wrap(
            spacing: AppDimens.xs,
            runSpacing: AppDimens.xs,
            children: selectedItems.map((item) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      itemLabel(item),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: AppDimens.fontSm,
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () => onRemove(item),
                      child: const Icon(
                        Icons.close,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}
