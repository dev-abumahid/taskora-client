import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/seeker/home/viewmodel/popular_providers_provider.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/provider_card.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

// Dummy data kept for reference (do not remove)
// final _dummyProviders = [
//   ProviderModel(
//     id: '1',
//     name: 'Ahmed Hassan',
//     avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=400',
//     categories: ['Handyman'],
//     skills: ['Plumbing', 'Electrical'],
//     avgRating: 4.9,
//     state: 'Dhaka',
//     ratePerHourWeekday: 500,
//     jobSuccessRate: 98,
//     isFavourite: false,
//   ),
//   ProviderModel(
//     id: '2',
//     name: 'Fatema Begum',
//     avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400&h=400',
//     categories: ['Cleaner'],
//     skills: ['Deep Cleaning'],
//     avgRating: 4.8,
//     state: 'Chattogram',
//     ratePerHourWeekday: 350,
//     jobSuccessRate: 95,
//     isFavourite: true,
//   ),
//   ProviderModel(
//     id: '3',
//     name: 'Rahim Khan',
//     avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400&h=400',
//     categories: ['Mover'],
//     skills: ['Furniture Moving'],
//     avgRating: 4.7,
//     state: 'Sylhet',
//     ratePerHourWeekday: 450,
//     jobSuccessRate: 92,
//     isFavourite: false,
//   ),
//   ProviderModel(
//     id: '4',
//     name: 'Karim Mia',
//     avatarUrl: 'https://images.unsplash.com/photo-1472099645785-5658bdf52673?w=400&h=400',
//     categories: ['Electrician'],
//     skills: ['Home Wiring'],
//     avgRating: 4.9,
//     state: 'Rajshahi',
//     ratePerHourWeekday: 550,
//     jobSuccessRate: 97,
//     isFavourite: true,
//   ),
// ];

class PopularProvidersSection extends ConsumerStatefulWidget {
  const PopularProvidersSection({super.key});

  @override
  ConsumerState<PopularProvidersSection> createState() =>
      _PopularProvidersSectionState();
}

class _PopularProvidersSectionState
    extends ConsumerState<PopularProvidersSection> {
  final _scrollController = ScrollController();

  bool _canScrollLeft = false;
  bool _canScrollRight = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateScrollButtons);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateScrollButtons();
    });
  }

  void _updateScrollButtons() {
    if (!mounted || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    final canScrollLeft = position.pixels > 5;
    final canScrollRight = position.maxScrollExtent > 5 &&
        position.pixels < (position.maxScrollExtent - 5);

    if (canScrollLeft != _canScrollLeft || canScrollRight != _canScrollRight) {
      setState(() {
        _canScrollLeft = canScrollLeft;
        _canScrollRight = canScrollRight;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateScrollButtons);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Enabled Popular Providers API
    final providersAsync = ref.watch(popularProvidersProvider);

    // Dummy async value for providers - simulates the real provider behavior
    // final providersAsync = AsyncValue.data(_dummyProviders);

    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    return Container(
      color: AppColors.background,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: isMobileOrTablet ? AppDimens.lg : AppDimens.xl3,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobileOrTablet ? AppDimens.md : AppDimens.pageHPadding,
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'POPULAR PROVIDERS',
                            style: ReferralFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2.6,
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
                                  text: 'Providers',
                                  style: TextStyle(color: Color(0xFF025FE0)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Verified local experts ready to help with your tasks',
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
                      _ExploreProvidersButton(
                        onTap: () => context.go(RouteNames.browseProviders),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppDimens.xl2),

                // ── Carousel / State Handling ──────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 400,
                  child: providersAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                    error: (err, _) => Center(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: AppColors.textSecondary,
                            size: 40,
                          ),
                          const SizedBox(height: AppDimens.sm),
                          Text(
                            'Failed to load providers',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: AppDimens.fontMd,
                            ),
                          ),
                          const SizedBox(height: AppDimens.md),
                          OutlinedButton.icon(
                            onPressed: () {
                              ref.invalidate(popularProvidersProvider);
                            },
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('Retry'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    data: (providers) {
                      if (providers.isEmpty) {
                        return const Center(
                          child: Text(
                            'No providers available right now.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: AppDimens.fontMd,
                            ),
                          ),
                        );
                      }

                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _updateScrollButtons();
                      });

                      return Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          Center(
                            child: ListView.builder(
                              controller: _scrollController,
                              scrollDirection: Axis.horizontal,
                              itemCount: providers.length,
                              shrinkWrap: true,
                              itemBuilder: (context, index) {
                                final p = providers[index];
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    right: AppDimens.md,
                                  ),
                                  child: ProviderCard(
                                    name: p.name.isNotEmpty
                                        ? p.name
                                        : 'Provider',
                                    providerId: p.id,
                                    trade: p.categories.isNotEmpty
                                        ? p.categories.first
                                        : (p.skills.isNotEmpty
                                              ? p.skills.first
                                              : 'Professional'),
                                    rating: p.avgRating,
                                    location: p.state ?? 'Australia',
                                    rate:
                                        (p.ratePerHourWeekday == null ||
                                            p.ratePerHourWeekday == 0)
                                        ? "N/A"
                                        : '\$${p.ratePerHourWeekday!.toStringAsFixed(0)} / hr',
                                    jobSuccess: (p.jobSuccessRate ?? 0).round(),
                                    isBookmarked: p.isFavourite,
                                    avatarUrl: p.avatarUrl,
                                    onViewProfile: () => context.go(
                                      RouteNames.providerProfile.replaceFirst(
                                        ':providerId',
                                        p.id,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          // Left Arrow (only shown if more than 3 providers and can scroll left)
                          if (providers.length > 3)
                            Positioned(
                              left: 0,
                              child: IgnorePointer(
                                ignoring: !_canScrollLeft,
                                child: AnimatedOpacity(
                                  opacity: _canScrollLeft ? 1.0 : 0.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: _ScrollArrow(
                                    icon: Icons.chevron_left,
                                    onTap: () {
                                      if (!_scrollController.hasClients) return;
                                      _scrollController.animateTo(
                                        (_scrollController.offset - 280).clamp(
                                          0.0,
                                          _scrollController
                                              .position
                                              .maxScrollExtent,
                                        ),
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          // Right Arrow (only shown if more than 3 providers and can scroll right)
                          if (providers.length > 3)
                            Positioned(
                              right: 0,
                              child: IgnorePointer(
                                ignoring: !_canScrollRight,
                                child: AnimatedOpacity(
                                  opacity: _canScrollRight ? 1.0 : 0.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: _ScrollArrow(
                                    icon: Icons.chevron_right,
                                    isSolid: false,
                                    onTap: () {
                                      if (!_scrollController.hasClients) return;
                                      _scrollController.animateTo(
                                        (_scrollController.offset + 280).clamp(
                                          0.0,
                                          _scrollController
                                              .position
                                              .maxScrollExtent,
                                        ),
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                    // ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Scroll Arrow ─────────────────────────────────────────────────────────────

class _ScrollArrow extends StatefulWidget {
  final IconData icon;
  final bool isSolid;
  final VoidCallback onTap;

  const _ScrollArrow({
    required this.icon,
    this.isSolid = false,
    required this.onTap,
  });

  @override
  State<_ScrollArrow> createState() => _ScrollArrowState();
}

class _ScrollArrowState extends State<_ScrollArrow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final solid = widget.isSolid || _hovered;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: solid ? AppColors.primary : Colors.white,
          shape: CircleBorder(
            side: solid
                ? BorderSide.none
                : const BorderSide(color: AppColors.cardBorder, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: Icon(
              widget.icon,
              size: 28,
              color: solid ? Colors.white : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ExploreProvidersButton extends StatefulWidget {
  final VoidCallback onTap;

  const _ExploreProvidersButton({required this.onTap});

  @override
  State<_ExploreProvidersButton> createState() =>
      _ExploreProvidersButtonState();
}

class _ExploreProvidersButtonState extends State<_ExploreProvidersButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 150),
                style: ReferralFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0874F8),
                  decoration: _isHovered
                      ? TextDecoration.underline
                      : TextDecoration.none,
                ),
                child: const Text('Explore all providers'),
              ),
              const SizedBox(width: 6),
              AnimatedSlide(
                duration: const Duration(milliseconds: 150),
                offset: _isHovered ? const Offset(0.25, 0) : Offset.zero,
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: Color(0xFF0874F8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
