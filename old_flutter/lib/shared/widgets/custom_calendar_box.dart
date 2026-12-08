import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';

class CustomCalendarBox extends StatefulWidget {
  final String? hintText;
  final String? label;
  final DateTime? value;
  final bool withTimePicker;
  final bool isRequired;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final ValueChanged<DateTime>? onChanged;
  final String? errorText;
  final bool enabled;
  final Color foregroundColor;
  final Color backgroundColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final BorderSide? border;

  const CustomCalendarBox({
    super.key,
    this.hintText,
    this.label,
    this.value,
    this.firstDate,
    this.lastDate,
    this.withTimePicker = false,
    this.isRequired = false,
    this.enabled = true,
    this.foregroundColor = AppColors.inputFieldForegroundColor,
    this.backgroundColor = AppColors.surface,
    this.borderRadius = 5.0,
    this.onChanged,
    this.errorText,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppDimens.sm,
      vertical: AppDimens.sm,
    ),
    this.border,
  });

  @override
  State<CustomCalendarBox> createState() => _CustomCalendarBoxState();
}

class _CustomCalendarBoxState extends State<CustomCalendarBox> {
  late String formattedDate;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.value != null) {
      formattedDate =
          "${widget.value!.day}/${widget.value!.month}/${widget.value!.year}";
    } else {
      formattedDate = "";
    }
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(CustomCalendarBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      if (widget.value != null) {
        formattedDate =
            "${widget.value!.day}/${widget.value!.month}/${widget.value!.year}";
      } else {
        formattedDate = "";
      }
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LabelledWidget(
      label: widget.label,
      isRequired: widget.isRequired,
      errorText: widget.errorText,
      color: widget.enabled ? widget.backgroundColor : const Color(0xFFE8E8E8),
      borderRadius: widget.borderRadius,
      border:
          widget.border ??
          BorderSide(
            color: _focusNode.hasFocus
                ? AppColors.primary
                : AppColors.cardBorder,
            width: 1,
          ),
      child: Focus(
        focusNode: _focusNode,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled
              ? () {
                  showDatePicker(
                    context: context,
                    initialDate:
                        widget.value ?? (widget.firstDate ?? DateTime.now()),
                    firstDate: widget.firstDate ?? DateTime(1900),
                    lastDate: widget.lastDate ?? DateTime(2100),
                  ).then((selectedDate) {
                    if (selectedDate != null) {
                      setState(() {
                        formattedDate =
                            "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}";
                        widget.onChanged?.call(selectedDate);
                      });
                    }
                  });
                }
              : null,
          child: Container(
            padding: widget.padding,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  formattedDate.isEmpty
                      ? widget.hintText ?? "Select Date"
                      : formattedDate,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: widget.enabled
                        ? (formattedDate.isNotEmpty
                              ? widget.foregroundColor
                              : widget.foregroundColor.withValues(alpha: 0.6))
                        : (formattedDate.isNotEmpty
                              ? widget.foregroundColor.withValues(alpha: 0.6)
                              : widget.foregroundColor.withValues(alpha: 0.3)),
                  ),
                ),
                Icon(
                  Icons.calendar_month,
                  color: AppColors.inputFieldForegroundColor,
                  size: AppDimens.iconSm,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
