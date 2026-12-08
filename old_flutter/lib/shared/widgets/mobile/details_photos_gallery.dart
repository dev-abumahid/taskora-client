import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class DetailsPhotosGallery extends StatelessWidget {
  final List<String> imageUrls;
  final bool isEditMode;
  final void Function(int index)? onRemove;
  final VoidCallback? onAdd;

  const DetailsPhotosGallery({
    super.key,
    required this.imageUrls,
    this.isEditMode = false,
    this.onRemove,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    const double imageHeight = 120.0;
    const double imageWidth = 160.0;

    return Visibility(
      visible: imageUrls.isNotEmpty,
      replacement: Text(
        "No photos provided",
        style: TextStyle(color: AppColors.textSecondary),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimens.md,
          children: [
            ...imageUrls.asMap().entries.map((entry) {
              final index = entry.key;
              final url = entry.value;
              return Stack(
                children: [
                  GestureDetector(
                    onTap: isEditMode ? null : () {},
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                      child: Image.network(
                        url,
                        width: imageWidth,
                        height: imageHeight,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) {
                            return AnimatedOpacity(
                              opacity: 1.0,
                              duration: const Duration(
                                milliseconds: 200,
                              ), // very fast fade
                              child: child,
                            );
                          }

                          // Static lightweight placeholder
                          return Container(
                            width: imageWidth,
                            height: imageHeight,
                            color: Colors.grey[200],
                            alignment: .center,
                            child: const Icon(Icons.image, color: Colors.grey),
                          );
                        },
                        errorBuilder: (_, __, ___) => Container(
                          width: imageWidth,
                          height: imageHeight,
                          color: Colors.grey[200],
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),
                    ),
                  ),
                  if (isEditMode)
                    Positioned(
                      top: AppDimens.xs,
                      right: AppDimens.xs,
                      child: GestureDetector(
                        onTap: () => onRemove?.call(index),
                        child: Container(
                          padding: const EdgeInsets.all(AppDimens.xxs / 2),
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: AppDimens.iconXl,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            }),

            if (isEditMode)
              GestureDetector(
                onTap: onAdd,
                child: Container(
                  width: imageWidth,
                  height: imageHeight,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    border: Border.all(
                      width: 1,
                      color: AppColors.primary.withValues(alpha: 0.5),
                    ),
                    borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                  ),
                  child: const Icon(
                    Icons.add_a_photo_outlined,
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
