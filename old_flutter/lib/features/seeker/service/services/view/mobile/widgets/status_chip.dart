import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(76),
        border: Border.all(width: 1, color: color),
        color: color.withValues(alpha: .1),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.w500,
          fontSize: 12,
          color: color,
          fontStyle: FontStyle.normal,
        ),
      ),
    );
  }
}
