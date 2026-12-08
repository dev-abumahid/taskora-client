import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class CustomMultiRadio extends StatelessWidget {
  final String? labelText;
  final String? errorText;
  final bool isRequired;
  final bool enabled;
  final Color backgroundColor;
  final Color radioTextColor;
  final double? labelTextSize;
  final Color? labelTextColor;
  final double radioTextSize;
  final double borderRadius;
  final BorderSide? border;
  final EdgeInsetsGeometry padding;
  final List<String> options;
  final Orientation orientation;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final Color? radioColor;

  const CustomMultiRadio({
    super.key,
    this.labelText,
    this.errorText,
    this.isRequired = false,
    this.enabled = true,
    this.radioTextColor = AppColors.textSecondary,
    this.radioTextSize = AppDimens.fontSmMd,
    this.radioColor = AppColors.primary,
    this.backgroundColor = Colors.transparent,
    this.labelTextColor,
    this.labelTextSize,
    this.borderRadius = 5.0,
    this.border = BorderSide.none,
    this.padding = const EdgeInsets.all(0),
    required this.options,
    required this.orientation,
    this.selectedIndex = -1,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final items = List.generate(options.length, (index) {
      return GestureDetector(
        onTap: enabled ? () => onChanged(index) : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center, // 1. Center alignment
          children: [
            Theme(
              data: Theme.of(context).copyWith(
                visualDensity: const VisualDensity(
                  horizontal: VisualDensity.minimumDensity,
                  vertical: VisualDensity.minimumDensity,
                ),
              ),
              child: Radio<int>(
                value: index,
                activeColor: radioColor,
                fillColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? radioColor
                      : radioTextColor.withAlpha(150),
                ),
                groupValue: selectedIndex,
                onChanged: enabled
                    ? (value) => value != null ? onChanged(value) : null
                    : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                options[index],
                style: TextStyle(
                  color: radioTextColor,
                  fontSize: radioTextSize,
                  height: 1.2, // 2. Normalize text line-height
                ),
                softWrap: true,
              ),
            ),
          ],
        ),
      );
    });

    return LabelledWidget(
      label: labelText,
      labelFontSize: labelTextSize,
      labelColor: labelTextColor,
      errorText: errorText,
      isRequired: isRequired,
      color: enabled ? backgroundColor : const Color(0xFFB9B9B9),
      borderRadius: borderRadius,
      border: border,
      padding: padding,
      child: _buildItems(items),
    );
  }

  Widget _buildItems(List<Widget> items) {
    if (orientation == Orientation.landscape) {
      return Wrap(
        spacing: 12,
        runSpacing: 6,
        children: items,
      ); // Slightly reduced layout gap for landscape mode
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 2,
                ), // Reduced gap between radio rows from 4 to 2
                child: item,
              ),
            )
            .toList(),
      );
    }
  }
}
