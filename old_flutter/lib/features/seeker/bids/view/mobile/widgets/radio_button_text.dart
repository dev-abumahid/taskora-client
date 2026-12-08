import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../app/theme/app_colors.dart';

class RadioButtonText<T> extends StatelessWidget {
  const RadioButtonText({
    super.key,
    required this.value,
    required this.suffix,
    this.groupValue,
    this.onChanged,
  });

  final T value;
  final String suffix;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: .min,
      children: [
        Radio<T>(value: value, groupValue: groupValue, onChanged: onChanged),
        Text(
          suffix,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w400,
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
