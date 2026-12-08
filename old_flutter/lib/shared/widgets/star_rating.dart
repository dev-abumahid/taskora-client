import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';

class StarRating extends StatelessWidget {
  final double rating;
  final int maxStars;
  final double size;
  final double spacing;

  const StarRating({
    super.key,
    required this.rating,
    this.maxStars = 5,
    this.size = 16,
    this.spacing = 2,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxStars, (i) {
        final starValue = i + 1;
        IconData icon;
        Color color;
        if (rating >= starValue) {
          icon = Icons.star_rounded;
          color = AppColors.starFilled;
        } else if (rating >= starValue - 0.5) {
          icon = Icons.star_half_rounded;
          color = AppColors.starFilled;
        } else {
          icon = Icons.star_rounded;
          color = AppColors.starEmpty;
        }
        return Padding(
          padding: EdgeInsets.only(right: i < maxStars - 1 ? spacing : 0),
          child: Icon(icon, size: size, color: color),
        );
      }),
    );
  }
}
