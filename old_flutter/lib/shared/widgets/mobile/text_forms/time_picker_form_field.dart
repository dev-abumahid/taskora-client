import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';

class TimePickerFormField extends StatefulWidget {
  final String? label;
  final TextStyle? labelStyle;
  final bool? isRequired;
  final bool? enable;
  final String? hint;
  final DateTime? value;
  final String? Function(String?)? validator;
  final ValueChanged<DateTime>? onChanged;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final Color? fillColor;

  const TimePickerFormField({
    super.key,
    this.label,
    this.labelStyle,
    this.isRequired,
    this.enable,
    this.hint,
    this.value,
    this.validator,
    this.onChanged,
    this.suffixIcon,
    this.prefixIcon,
    this.fillColor,
  });

  @override
  State<TimePickerFormField> createState() => _TimePickerFormFieldState();
}

class _TimePickerFormFieldState extends State<TimePickerFormField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _formatTime(widget.value));
  }

  @override
  void didUpdateWidget(covariant TimePickerFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      final newText = _formatTime(widget.value);
      if (_controller.text != newText) {
        // Use post frame callback to avoid "setState() or markNeedsBuild() called during build"
        // which happens because updating the controller notifies the FormField/Form.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _controller.text = newText;
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatTime(DateTime? time) {
    if (time == null) return "";
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return "$hour:$minute $period";
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: widget.value != null
          ? TimeOfDay(hour: widget.value!.hour, minute: widget.value!.minute)
          : TimeOfDay.now(),
    );

    if (picked != null) {
      final now = DateTime.now();
      final selectedDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        picked.hour,
        picked.minute,
      );

      widget.onChanged?.call(selectedDateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PrimaryTextFormField(
      controller: _controller,
      label: widget.label,
      labelStyle: widget.labelStyle,
      isRequired: widget.isRequired,
      enable: widget.enable,
      readOnly: true,
      hint: widget.hint,
      validator: widget.validator,
      onTap: (widget.enable ?? true) ? _pickTime : null,
      suffixIcon:
          widget.suffixIcon ??
          const Icon(
            Icons.access_time,
            size: AppDimens.iconSm,
            color: AppColors.textSecondary,
          ),
      prefixIcon: widget.prefixIcon,
      fillColor: widget.fillColor,
    );
  }
}
