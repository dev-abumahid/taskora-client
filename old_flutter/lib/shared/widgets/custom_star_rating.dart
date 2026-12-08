import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';

class CustomStarRating extends StatelessWidget {
  final int rating;
  final int maxStars;
  final double size;
  final double spacing;
  final ValueChanged<int>? onChanged;

  const CustomStarRating({
    super.key,
    required this.rating,
    this.maxStars = 5,
    this.size = 16,
    this.spacing = 2,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxStars, (i) {
        final starValue = i + 1;

        // Determine if this star should be filled or empty based on integer comparison
        final bool isFilled = rating >= starValue;
        final IconData icon = Icons.star_rounded;
        final Color color = isFilled
            ? AppColors.starFilled
            : AppColors.starEmpty;

        return GestureDetector(
          onTapDown: onChanged == null ? null : (_) => onChanged!((i + 1)),
          child: Padding(
            padding: EdgeInsets.only(right: i < maxStars - 1 ? spacing : 0),
            // Add hitTestBehavior to ensure clicks between icons are caught if needed,
            // though individual padding logic usually suffices.
            child: Icon(icon, size: size, color: color),
          ),
        );
      }),
    );
  }
}
