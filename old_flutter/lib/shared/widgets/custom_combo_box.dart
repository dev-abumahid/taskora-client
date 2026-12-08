import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class CustomComboBox extends StatefulWidget {
  final String? hintText;
  final String? labelText;

  final double? labelTextSize;
  final Color? labelTextColor;
  final String? iconPath;
  final String? errorText;
  final bool isRequired;
  final Function(int)? onChanged;
  final Color backgroundColor;
  final Color foregroundColor;
  final double borderRadius;
  final BorderSide? border;
  final EdgeInsetsGeometry padding;
  final List<DropdownMenuItem<String>> items;
  final bool enabled;
  final int selectedIndex;

  const CustomComboBox({
    super.key,
    this.labelText,
    this.labelTextSize,
    this.labelTextColor,
    this.hintText = "Hint text",
    this.errorText,
    this.items = const [],
    this.iconPath,
    this.isRequired = false,
    this.onChanged,
    this.backgroundColor = AppColors.surface,
    this.foregroundColor = AppColors.textSecondary,
    this.borderRadius = 5.0,
    this.border,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppDimens.sm,
      vertical: AppDimens.sm,
    ),
    this.enabled = true,
    this.selectedIndex = 0,
  });

  @override
  State<CustomComboBox> createState() => _CustomComboBoxState();
}

class _CustomComboBoxState extends State<CustomComboBox> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedIndex;
  }

  @override
  void didUpdateWidget(CustomComboBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      _selectedIndex = widget.selectedIndex;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LabelledWidget(
      label: widget.labelText,
      labelFontSize: widget.labelTextSize,
      labelColor: widget.labelTextColor,
      errorText: widget.errorText,
      isRequired: widget.isRequired,
      color: widget.enabled
          ? widget.backgroundColor
          : const Color.fromARGB(130, 225, 225, 225),
      borderRadius: widget.borderRadius,
      border: widget.border,
      padding: widget.padding,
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
            child: SizedBox(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  isDense: true,
                  dropdownColor: widget.backgroundColor,
                  hint: Text(
                    widget.hintText ?? '',
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: widget.enabled
                          ? widget.foregroundColor.withValues(alpha: 0.6)
                          : widget.foregroundColor.withValues(alpha: 0.3),
                      fontSize: AppDimens.fontSm,
                    ),
                  ),
                  value:
                      (_selectedIndex >= 0 &&
                          _selectedIndex < widget.items.length)
                      ? widget.items[_selectedIndex].value
                      : null,
                  items: widget.items,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: widget.enabled
                        ? widget.foregroundColor
                        : widget.foregroundColor.withValues(alpha: 0.6),
                    fontSize: AppDimens.fontSm,
                  ),
                  onChanged: widget.enabled
                      ? (value) {
                          if (value != null) {
                            final newIndex = widget.items.indexWhere(
                              (item) => item.value == value,
                            );
                            if (newIndex != -1) {
                              setState(() {
                                _selectedIndex = newIndex;
                              });
                              if (widget.onChanged != null) {
                                widget.onChanged!(newIndex);
                              }
                            }
                          }
                          FocusScope.of(context).requestFocus(FocusNode());
                        }
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
