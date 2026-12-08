import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/image_viewer.dart';

class PhotoGallery extends StatelessWidget {
  final List<String> imageUrls;
  final bool isEditMode;
  final void Function(int index)? onRemove;
  final VoidCallback? onAdd;

  const PhotoGallery({
    super.key,
    required this.imageUrls,
    this.isEditMode = false,
    this.onRemove,
    this.onAdd,
  });

  void _openImageViewer(BuildContext context, int initialIndex) {
    ImageViewerDialog.show(context, imageUrls, initialIndex: initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    const double imageHeight = 120.0;
    const double imageWidth = 160.0;

    return SingleChildScrollView(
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
                  onTap: isEditMode
                      ? null
                      : () => _openImageViewer(context, index),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                    child: CachedNetworkImage(
                      imageUrl: url,
                      width: imageWidth,
                      height: imageHeight,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: imageWidth,
                        height: imageHeight,
                        color: Colors.grey[200],
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: imageWidth,
                        height: imageHeight,
                        color: Colors.grey[200],
                        child: const Icon(Icons.error),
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
    );
  }
}
