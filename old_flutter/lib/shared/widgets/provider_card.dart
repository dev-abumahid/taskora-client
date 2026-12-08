import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/viewmodel/favorite_provider_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/viewmodel/get_favourite_provider_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/home/viewmodel/popular_providers_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/star_rating.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

/// Reusable provider card
class ProviderCard extends ConsumerStatefulWidget {
  final String providerId;
  final String name;
  final String trade;
  final double rating;
  final String location;
  final String rate;
  final int jobSuccess;
  final bool isBookmarked;
  final String? avatarUrl;
  final VoidCallback? onViewProfile;
  final VoidCallback? onBookmarkChanged;
  final double? width;

  const ProviderCard({
    super.key,
    required this.providerId,
    required this.name,
    required this.trade,
    required this.rating,
    required this.location,
    required this.rate,
    required this.jobSuccess,
    this.isBookmarked = false,
    this.avatarUrl,
    this.onViewProfile,
    this.onBookmarkChanged,
    this.width = 260,
  });

  @override
  ConsumerState<ProviderCard> createState() => _ProviderCardState();
}

class _ProviderCardState extends ConsumerState<ProviderCard> {
  late bool _isBookmarked;
  bool _isHovered = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _isBookmarked = widget.isBookmarked;
  }

  @override
  void didUpdateWidget(covariant ProviderCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isBookmarked != widget.isBookmarked) {
      _isBookmarked = widget.isBookmarked;
    }
  }

  Future<void> _toggleFavourite() async {
    final notifier = ref.read(favoritesProvider.notifier);
    final previousBookmarkState = _isBookmarked;

    // Optimistically update local UI state
    setState(() {
      _loading = true;
      _isBookmarked = !_isBookmarked;
    });

    try {
      if (previousBookmarkState) {
        await notifier.removeFavorite(widget.providerId);
      } else {
        await notifier.addFavorite(widget.providerId);
      }

      ref.invalidate(popularProvidersProvider);
      ref.invalidate(getFavouriteProviderViewModelProvider);
      widget.onBookmarkChanged?.call();

      if (!mounted) return;
      final actionText = previousBookmarkState ? 'removed from' : 'added to';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.name} $actionText favourites'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _isBookmarked = previousBookmarkState);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update favourites. Please try again.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.015 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          width: widget.width,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            border: Border.all(
              color: _isHovered ? AppColors.primary : AppColors.cardBorder,
              width: 1,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.14),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── TOP SECTION (White) ──────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.md,
                  AppDimens.md,
                  AppDimens.md,
                  AppDimens.mdLg,
                ),
                child: Stack(
                  children: [
                    // Top Right Star Bookmark
                    Align(
                      alignment: Alignment.topRight,
                      child: Tooltip(
                        message: _isBookmarked
                            ? 'Remove from favourites'
                            : 'Add to favourites',
                        child: MouseRegion(
                          cursor: _loading
                              ? SystemMouseCursors.basic
                              : SystemMouseCursors.click,
                          child: InkWell(
                            onTap: _loading ? null : _toggleFavourite,
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusFull,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: _isBookmarked
                                    ? AppColors.primary.withValues(alpha: 0.1)
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                                border: _isBookmarked
                                    ? null
                                    : Border.all(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.22,
                                        ),
                                      ),
                              ),
                              child: _loading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.primary,
                                      ),
                                    )
                                  : Icon(
                                      _isBookmarked
                                          ? Icons.star_rounded
                                          : Icons.star_border_rounded,
                                      color: _isBookmarked
                                          ? AppColors.primary
                                          : AppColors.primary.withValues(
                                              alpha: 0.55,
                                            ),
                                      size: 20,
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Main Content Top
                    Center(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 6),
                          // Avatar
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: AppColors.primary.withValues(
                              alpha: 0.1,
                            ),
                            backgroundImage:
                                (widget.avatarUrl != null &&
                                    widget.avatarUrl!.isNotEmpty)
                                ? NetworkImage(widget.avatarUrl!)
                                : null,
                            child:
                                (widget.avatarUrl == null ||
                                    widget.avatarUrl!.isEmpty)
                                ? const Icon(
                                    Icons.person_rounded,
                                    size: 38,
                                    color: AppColors.primary,
                                  )
                                : null,
                          ),
                          const SizedBox(height: AppDimens.md),

                          // Name
                          Text(
                            widget.name,
                            textAlign: TextAlign.center,
                            style: ReferralFonts.poppins(
                              fontSize: AppDimens.fontLg,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),

                          // Trade / Category
                          Tooltip(
                            message: widget.trade,
                            child: Text(
                              widget.trade,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ReferralFonts.roboto(
                                fontSize: AppDimens.fontMd,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppDimens.sm),

                          // Rating badge + stars
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    borderRadius: BorderRadius.circular(
                                      AppDimens.radiusSm,
                                    ),
                                  ),
                                  child: Text(
                                    widget.rating.toStringAsFixed(1),
                                    style: ReferralFonts.poppins(
                                      fontSize: AppDimens.fontXs,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppDimens.xs),
                                StarRating(rating: widget.rating, size: 17),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── BOTTOM SECTION (Light Teal) ──────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.mdLg,
                  vertical: AppDimens.mdLg,
                ),
                decoration: const BoxDecoration(color: Color(0xFFEEFAFA)),
                child: Column(
                  children: [
                    // Stats row
                    Row(
                      children: [
                        Expanded(
                          child: _StatCol(
                            label: 'Location',
                            value: widget.location,
                            icon: Icons.location_on_outlined,
                          ),
                        ),
                        const SizedBox(width: AppDimens.xs),
                        Expanded(
                          child: _StatCol(label: 'Rate', value: widget.rate),
                        ),
                        const SizedBox(width: AppDimens.xs),
                        Expanded(
                          child: _StatCol(
                            label: 'Job Success',
                            value: '${widget.jobSuccess}%',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimens.mdLg),

                    // View Profile button
                    PrimaryButton(
                      label: 'View Profile',
                      onPressed: widget.onViewProfile ?? () {},
                      height: 46,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Stat Column ───────────────────────────────────────────────────────────────

class _StatCol extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;

  const _StatCol({required this.label, required this.value, this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ReferralFonts.roboto(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: AppColors.textPrimary),
              const SizedBox(width: 3),
            ],
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ReferralFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
