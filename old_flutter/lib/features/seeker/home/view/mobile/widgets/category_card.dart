import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../app/theme/app_colors.dart';
import '../../../../../../core/utils/category_asset_helper.dart';
import '../../../../../landing/model/category_model.dart';

class CategoryCard extends StatefulWidget {
  const CategoryCard({
    super.key,
    required this.category,
    this.onTap,
    this.width,
    this.height,
  });

  final CategoryItemModel category;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final name = widget.category.name.isNotEmpty
        ? widget.category.name
        : (widget.category.level.isNotEmpty
            ? widget.category.level
            : 'Category');

    final hasValidBanner = widget.category.bannerUrl != null &&
        widget.category.bannerUrl!.trim().isNotEmpty &&
        widget.category.bannerUrl!.startsWith('http');

    final displayBanner = hasValidBanner
        ? widget.category.bannerUrl!.trim()
        : CategoryAssetHelper.getWebBanner(name);

    final hasValidIcon = widget.category.iconUrl != null &&
        widget.category.iconUrl!.trim().isNotEmpty &&
        widget.category.iconUrl!.startsWith('http');

    final fallbackIcon = CategoryAssetHelper.getWebIcon(name);

    final cardContent = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12315B82),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: _isPressed ? AppColors.primary : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Cover / Banner
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Image.network(
                      displayBanner,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: const Color(0xFFEFF6FF),
                          child: const Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: const Color(0xFFEFF6FF),
                          child: Center(
                            child: Icon(
                              fallbackIcon,
                              size: 26,
                              color: AppColors.primary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Floating circular icon badge overlapping bottom-left of the banner
                  Positioned(
                    left: 8,
                    bottom: -11,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x1E000000),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(3),
                      child: Center(
                        child: hasValidIcon
                            ? ClipOval(
                                child: Image.network(
                                  widget.category.iconUrl!.trim(),
                                  width: 14,
                                  height: 14,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Icon(
                                    fallbackIcon,
                                    color: AppColors.primary,
                                    size: 13,
                                  ),
                                ),
                              )
                            : Icon(
                                fallbackIcon,
                                color: AppColors.primary,
                                size: 13,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Category Title
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 13, 9, 9),
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return InkWell(
      onTap: widget.onTap,
      onHighlightChanged: (val) => setState(() => _isPressed = val),
      borderRadius: BorderRadius.circular(8),
      child: (widget.width != null || widget.height != null)
          ? SizedBox(
              width: widget.width,
              height: widget.height,
              child: cardContent,
            )
          : cardContent,
    );
  }
}
