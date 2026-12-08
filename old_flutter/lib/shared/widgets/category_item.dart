import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/category_asset_helper.dart';

class CategoryItem extends StatefulWidget {
  final String? emoji;
  final String? iconUrl;
  final String name;
  final String? taskCount;
  final VoidCallback? onTap;

  const CategoryItem({
    super.key,
    this.emoji,
    this.iconUrl,
    required this.name,
    this.taskCount,
    this.onTap,
  });

  @override
  State<CategoryItem> createState() => _CategoryItemState();
}

class _CategoryItemState extends State<CategoryItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final hasIcon = widget.iconUrl != null &&
        widget.iconUrl!.trim().isNotEmpty &&
        widget.iconUrl!.startsWith('http');

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.07 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          height: 160,
          decoration: BoxDecoration(
            color: _isHovered ? AppColors.primaryLight : AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            border: Border.all(
              color: _isHovered ? AppColors.primary : AppColors.cardBorder,
              width: _isHovered ? 2 : 1,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.15),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.md,
                  vertical: AppDimens.smMd,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasIcon)
                      Image.network(
                        widget.iconUrl!.trim(),
                        height: 48,
                        width: 48,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            CategoryAssetHelper.getWebIcon(widget.name),
                            size: 36,
                            color: AppColors.primary,
                          );
                        },
                      )
                    else if (widget.emoji != null && widget.emoji!.isNotEmpty)
                      Text(
                        widget.emoji!,
                        style: const TextStyle(fontSize: 36),
                      )
                    else
                      Icon(
                        CategoryAssetHelper.getWebIcon(widget.name),
                        size: 36,
                        color: AppColors.primary,
                      ),
                    const SizedBox(height: AppDimens.sm),
                    Flexible(
                      child: Text(
                        widget.name.isNotEmpty ? widget.name : 'Category',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: AppDimens.fontMdLg,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (widget.taskCount != null &&
                        widget.taskCount!.isNotEmpty) ...[
                      const SizedBox(height: AppDimens.xs),
                      Text(
                        widget.taskCount!,
                        style: const TextStyle(
                          fontSize: AppDimens.fontSm,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
