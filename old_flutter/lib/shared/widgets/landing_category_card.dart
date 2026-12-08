import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/core/utils/category_asset_helper.dart';

class LandingCategoryCard extends StatefulWidget {
  final String id;
  final String name;
  final String? bannerUrl;
  final String? iconUrl;
  final VoidCallback onTap;

  const LandingCategoryCard({
    super.key,
    required this.id,
    required this.name,
    this.bannerUrl,
    this.iconUrl,
    required this.onTap,
  });

  @override
  State<LandingCategoryCard> createState() => _LandingCategoryCardState();
}

class _LandingCategoryCardState extends State<LandingCategoryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final hasValidBanner = widget.bannerUrl != null &&
        widget.bannerUrl!.trim().isNotEmpty &&
        widget.bannerUrl!.startsWith('http');

    final displayBanner = hasValidBanner
        ? widget.bannerUrl!.trim()
        : CategoryAssetHelper.getWebBanner(widget.name);

    final hasValidIcon = widget.iconUrl != null &&
        widget.iconUrl!.trim().isNotEmpty &&
        widget.iconUrl!.startsWith('http');

    final fallbackIcon = CategoryAssetHelper.getWebIcon(widget.name);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(7),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14315B82),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: _isHovered
                  ? const Color(0xFF0874F8)
                  : const Color(0xFFDCE7F1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(7),
                      ),
                      child: Image.network(
                        displayBanner,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => ColoredBox(
                          color: const Color(0xFFE7F3FF),
                          child: Center(
                            child: Icon(
                              fallbackIcon,
                              color: const Color(0xFF0874F8),
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 8,
                      bottom: -10,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x14000000),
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
                                    widget.iconUrl!.trim(),
                                    width: 14,
                                    height: 14,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Icon(
                                      fallbackIcon,
                                      color: const Color(0xFF0874F8),
                                      size: 13,
                                    ),
                                  ),
                                )
                              : Icon(
                                  fallbackIcon,
                                  color: const Color(0xFF0874F8),
                                  size: 13,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
                child: Text(
                  widget.name.isNotEmpty ? widget.name : 'Category',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF07134A),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
