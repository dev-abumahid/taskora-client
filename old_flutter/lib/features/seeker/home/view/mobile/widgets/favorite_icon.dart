import 'package:flutter/material.dart';

import '../../../../../../app/theme/app_colors.dart';

class FavoriteIcon extends StatelessWidget {
  const FavoriteIcon({super.key, this.isBookmarked = false, this.onTap});

  final bool isBookmarked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isBookmarked
              ? AppColors.primary.withValues(alpha: 0.1)
              : Colors.transparent,
          shape: BoxShape.circle,
          border: isBookmarked
              ? null
              : Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Icon(
          isBookmarked ? Icons.star_rounded : Icons.star_border_rounded,
          color: isBookmarked
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: 0.5),
          size: 24,
        ),
      ),
    );
  }
}
