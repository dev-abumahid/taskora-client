import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

/// Circular navigation arrow button shared by landing carousels.
/// Styling matches the arrow button used in CategoriesSection.
class ArrowButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const ArrowButton({super.key, required this.icon, required this.onTap});

  @override
  State<ArrowButton> createState() => _ArrowButtonState();
}

class _ArrowButtonState extends State<ArrowButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _isHovered ? AppColors.primary : AppColors.surface,
      shape: const CircleBorder(),
      elevation: _isHovered ? 6 : 2,
      shadowColor: _isHovered ? AppColors.primary.withAlpha(80) : null,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (value) => setState(() => _isHovered = value),
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.sm),
          child: Icon(
            widget.icon,
            size: 24,
            color: _isHovered ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
