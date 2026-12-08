import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';

class NoDataWidget extends StatelessWidget {
  const NoDataWidget({super.key, this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text ?? 'No data found! Please try again later.',
        style: GoogleFonts.inter(
          fontWeight: FontWeight.w400,
          fontSize: 14,
          color: AppColors.textPrimary,
          fontStyle: FontStyle.normal,
        ),
      ),
    );
  }
}
