import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/category_asset_helper.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/category_model.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/category_provider.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';

class CategoriesSection extends ConsumerStatefulWidget {
  const CategoriesSection({super.key});

  @override
  ConsumerState<CategoriesSection> createState() => _CategoriesSectionState();
}

class _CategoriesSectionState extends ConsumerState<CategoriesSection> {
  final _controller = ScrollController();
  static const double _cardWidth = 210.0;
  static const double _cardSpacing = 16.0;
  static const double _scrollStep = _cardWidth + _cardSpacing;
  static const int _kVirtualCount = 1000;

  bool _canScrollLeft = false;
  bool _canScrollRight = true;
  bool _isHovered = false;
  Timer? _autoScrollTimer;

  static _CategoryData _fromCategoryItem(CategoryItemModel item) {
    final name = item.level.trim();
    final hasBanner =
        item.bannerUrl != null &&
        item.bannerUrl!.trim().isNotEmpty &&
        item.bannerUrl!.startsWith('http');
    final hasIcon =
        item.iconUrl != null &&
        item.iconUrl!.trim().isNotEmpty &&
        item.iconUrl!.startsWith('http');

    return _CategoryData(
      id: item.value,
      name: name,
      bannerUrl: hasBanner
          ? item.bannerUrl!.trim()
          : CategoryAssetHelper.getWebBanner(name),
      iconUrl: hasIcon ? item.iconUrl!.trim() : null,
      fallbackIcon: CategoryAssetHelper.getWebIcon(name),
    );
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(_updateScrollButtons);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startAutoScroll());
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_controller.hasClients || _isHovered) return;

      _controller.animateTo(
        _controller.offset + _scrollStep,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  void _updateScrollButtons() {
    if (!mounted || !_controller.hasClients) return;
    final position = _controller.position;
    final canScrollLeft = position.pixels > 0;
    final canScrollRight = position.pixels < position.maxScrollExtent;

    if (canScrollLeft != _canScrollLeft || canScrollRight != _canScrollRight) {
      setState(() {
        _canScrollLeft = canScrollLeft;
        _canScrollRight = canScrollRight;
      });
    }
  }

  void _scrollLeft() {
    if (!_controller.hasClients) return;
    _controller.animateTo(
      (_controller.offset - _scrollStep).clamp(0.0, double.infinity),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _scrollRight() {
    if (!_controller.hasClients) return;
    _controller.animateTo(
      (_controller.offset + _scrollStep).clamp(
        0.0,
        _controller.position.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _controller.removeListener(_updateScrollButtons);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(popularCategoriesProvider);
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: (isMobileOrTablet) ? AppDimens.mdLg : 48,
        horizontal: (isMobileOrTablet)
            ? AppDimens.mdLg
            : AppDimens.pageHPadding,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BROWSE SERVICES',
                          style: ReferralFonts.poppins(
                            fontSize: isMobileOrTablet ? 13 : 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: isMobileOrTablet ? 2.0 : 2.2,
                            color: const Color(0xFF0874F8),
                          ),
                        ),
                        const SizedBox(height: 8),
                        RichText(
                          text: TextSpan(
                            style: ReferralFonts.poppins(
                              fontSize: isMobileOrTablet ? 28 : 34,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF07134A),
                              height: 1.06,
                              letterSpacing: -1.5,
                            ),
                            children: const [
                              TextSpan(text: 'Popular '),
                              TextSpan(
                                text: 'Categories',
                                style: TextStyle(color: Color(0xFF025FE0)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Find help across dozens of service categories',
                          style: ReferralFonts.roboto(
                            fontSize: isMobileOrTablet ? 15 : 17,
                            color: const Color(0xFF66728A),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isMobileOrTablet) ...[
                    const SizedBox(width: AppDimens.md),
                    _ExploreCategoriesButton(
                      onTap: () => context.go(RouteNames.categories),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppDimens.xl2),

              // Carousel + arrows based on API response
              categoriesAsync.when(
                loading: () => const SizedBox(
                  height: 240,
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF0874F8)),
                  ),
                ),
                error: (err, _) => SizedBox(
                  height: 240,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Failed to load categories',
                          style: TextStyle(color: Colors.red, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () =>
                              ref.invalidate(popularCategoriesProvider),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (apiItems) {
                  if (apiItems.isEmpty) {
                    return const SizedBox(
                      height: 240,
                      child: Center(
                        child: Text(
                          'No categories available from API',
                          style: TextStyle(color: Color(0xFF66728A)),
                        ),
                      ),
                    );
                  }

                  final categories = apiItems.map(_fromCategoryItem).toList();

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: SizedBox(
                      height: 240,
                      child: MouseRegion(
                        onEnter: (_) => setState(() => _isHovered = true),
                        onExit: (_) => setState(() => _isHovered = false),
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              height: 214,
                              child: ListView.builder(
                                controller: _controller,
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 8,
                                ),
                                itemCount: categories.length > 3
                                    ? _kVirtualCount
                                    : categories.length,
                                itemBuilder: (context, index) {
                                  final cat =
                                      categories[index % categories.length];
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      right: _cardSpacing,
                                    ),
                                    child: SizedBox(
                                      width: _cardWidth,
                                      child: _CategoryCard(
                                        category: cat,
                                        onTap: () {
                                          context.push(
                                            RouteNames.categoryDetails
                                                .replaceFirst(
                                                  ':categoryId',
                                                  cat.id,
                                                ),
                                            extra: {'categoryName': cat.name},
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            if (categories.length > 3)
                              Positioned(
                                left: isMobileOrTablet ? 4 : -24,
                                child: IgnorePointer(
                                  ignoring: !_canScrollLeft,
                                  child: AnimatedOpacity(
                                    opacity: _canScrollLeft ? 1.0 : 0.0,
                                    duration: const Duration(milliseconds: 200),
                                    child: _ArrowButton(
                                      icon: Icons.chevron_left,
                                      onTap: _scrollLeft,
                                    ),
                                  ),
                                ),
                              ),
                            if (categories.length > 3)
                              Positioned(
                                right: isMobileOrTablet ? 4 : -24,
                                child: IgnorePointer(
                                  ignoring: !_canScrollRight,
                                  child: AnimatedOpacity(
                                    opacity: _canScrollRight ? 1.0 : 0.0,
                                    duration: const Duration(milliseconds: 200),
                                    child: _ArrowButton(
                                      icon: Icons.chevron_right,
                                      onTap: _scrollRight,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              if (isMobileOrTablet) ...[
                const SizedBox(height: AppDimens.xl2),
                Center(
                  child: _ExploreCategoriesButton(
                    onTap: () => context.go(RouteNames.categories),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ArrowButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ArrowButton({required this.icon, required this.onTap});

  @override
  State<_ArrowButton> createState() => _ArrowButtonState();
}

class _ArrowButtonState extends State<_ArrowButton> {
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
        onHover: (val) => setState(() => _isHovered = val),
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

class _CategoryData {
  final String id;
  final String name;
  final String bannerUrl;
  final String? iconUrl;
  final IconData fallbackIcon;

  const _CategoryData({
    required this.id,
    required this.name,
    required this.bannerUrl,
    this.iconUrl,
    required this.fallbackIcon,
  });
}

class _CategoryCard extends StatefulWidget {
  final _CategoryData category;
  final VoidCallback onTap;

  const _CategoryCard({required this.category, required this.onTap});

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final hasIcon =
        widget.category.iconUrl != null &&
        widget.category.iconUrl!.trim().isNotEmpty &&
        widget.category.iconUrl!.startsWith('http');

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
                        widget.category.bannerUrl,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            ColoredBox(
                              color: const Color(0xFFE7F3FF),
                              child: Center(
                                child: Icon(
                                  widget.category.fallbackIcon,
                                  color: const Color(0xFF0874F8),
                                  size: 26,
                                ),
                              ),
                            ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      bottom: -14,
                      child: Container(
                        width: 28,
                        height: 28,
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
                        padding: const EdgeInsets.all(4),
                        child: Center(
                          child: hasIcon
                              ? ClipOval(
                                  child: Image.network(
                                    widget.category.iconUrl!,
                                    width: 14,
                                    height: 14,
                                    fit: BoxFit.contain,
                                    errorBuilder:
                                        (context, error, stackTrace) => Icon(
                                          widget.category.fallbackIcon,
                                          color: const Color(0xFF0874F8),
                                          size: 14,
                                        ),
                                  ),
                                )
                              : Icon(
                                  widget.category.fallbackIcon,
                                  color: const Color(0xFF0874F8),
                                  size: 14,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                child: Text(
                  widget.category.name.isNotEmpty
                      ? widget.category.name
                      : 'Category',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ReferralFonts.poppins(
                    color: const Color(0xFF07134A),
                    fontSize: 16,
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

class _ExploreCategoriesButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ExploreCategoriesButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.arrow_forward, color: Color(0xFF0871ED), size: 14),
      label: Text(
        'Explore all categories',
        style: ReferralFonts.poppins(
          color: const Color(0xFF0871ED),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
