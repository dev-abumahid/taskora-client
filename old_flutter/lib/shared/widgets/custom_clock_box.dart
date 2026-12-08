import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';

class CustomClockBox extends StatefulWidget {
  final String? hintText;
  final String? label;
  final DateTime? value;
  final bool isRequired;
  final Color backgroundColor;
  final double borderRadius;
  final BorderSide? border;
  final EdgeInsetsGeometry padding;
  final ValueChanged<DateTime>? onChanged;
  final bool enabled;

  const CustomClockBox({
    super.key,
    this.hintText,
    this.label,
    this.value,
    this.isRequired = false,
    this.backgroundColor = AppColors.surface,
    this.borderRadius = 5.0,
    this.border,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppDimens.sm,
      vertical: AppDimens.sm,
    ),
    this.onChanged,
    this.enabled = true,
  });

  @override
  State<CustomClockBox> createState() => _CustomClockBoxState();
}

class _CustomClockBoxState extends State<CustomClockBox> {
  late String formattedTime;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.value != null) {
      final hour = widget.value!.hour % 12 == 0 ? 12 : widget.value!.hour % 12;
      final minute = widget.value!.minute.toString().padLeft(2, '0');
      final period = widget.value!.hour >= 12 ? 'PM' : 'AM';
      formattedTime = "$hour:$minute $period";
    } else {
      formattedTime = "";
    }
    _focusNode.addListener(() => setState(() {}));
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
      color: widget.enabled ? widget.backgroundColor : const Color(0xFFB9B9B9),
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
      child: Focus(
        focusNode: _focusNode,
        child: GestureDetector(
          onTap: widget.enabled
              ? () {
                  showTimePicker(
                    context: context,
                    initialTime: widget.value != null
                        ? TimeOfDay(
                            hour: widget.value!.hour,
                            minute: widget.value!.minute,
                          )
                        : TimeOfDay.now(),
                  ).then((selectedTime) {
                    if (selectedTime != null) {
                      setState(() {
                        final now = DateTime.now();
                        final selectedDateTime = DateTime(
                          now.year,
                          now.month,
                          now.day,
                          selectedTime.hour,
                          selectedTime.minute,
                        );
                        final hour = selectedTime.hour % 12 == 0
                            ? 12
                            : selectedTime.hour % 12;
                        final minute = selectedTime.minute.toString().padLeft(
                          2,
                          '0',
                        );
                        final period = selectedTime.hour >= 12 ? 'PM' : 'AM';
                        formattedTime = "$hour:$minute $period";

                        widget.onChanged?.call(selectedDateTime);
                      });
                    }
                  });
                }
              : null,
          child: Container(
            color: Colors.transparent,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: AppDimens.sm,
              children: [
                Text(
                  formattedTime.isEmpty
                      ? widget.hintText ?? "Select Time"
                      : formattedTime,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: formattedTime.isEmpty
                        ? AppColors.inputFieldForegroundColor.withValues(
                            alpha: 0.6,
                          )
                        : AppColors.inputFieldForegroundColor,
                  ),
                ),

                Icon(
                  Icons.access_time,
                  size: AppDimens.iconSm,
                  color: AppColors.inputFieldForegroundColor.withValues(
                    alpha: 0.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
