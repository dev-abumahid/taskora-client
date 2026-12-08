import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../app/theme/app_colors.dart';

class InfoMatrix extends StatelessWidget {
  const InfoMatrix({
    super.key,
    required this.title,
    required this.value,
    this.prefix,
  });

  final String title;
  final String value;
  final Widget? prefix;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w400,
            fontSize: 10,
            color: AppColors.textSecondary,
            fontStyle: FontStyle.normal,
          ),
        ),
        SizedBox(height: 5),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ?prefix,

            if (prefix != null) SizedBox(width: 2),

            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                  color: AppColors.textPrimary,
                  fontStyle: FontStyle.normal,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
