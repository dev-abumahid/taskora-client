import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/widgets/arrow_button.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/testimonials_provider.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/review_card.dart';

/// "See what people are getting done" section
/// Reconstructed to match Taskora Final Preview 7 Pages.html (`<section class="rv">`).
class ReviewsSection extends ConsumerStatefulWidget {
  const ReviewsSection({super.key});

  @override
  ConsumerState<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends ConsumerState<ReviewsSection> {
  final _scrollController = ScrollController();
  final _sectionKey = GlobalKey();
  Timer? _autoScrollTimer;
  bool _isHovered = false;

  static const double _kCardWidth = 300.0;
  static const double _kCardSpacing = 16.0;
  static const double _kStep = _kCardWidth + _kCardSpacing; // 316.0
  static const int _kVirtualCount = 1000;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startAutoScroll());
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 3500), (_) {
      if (!mounted || !_scrollController.hasClients || _isHovered) return;
      final maxExtent = _scrollController.position.maxScrollExtent;
      final current = _scrollController.offset;
      final target = (current + _kStep >= maxExtent) ? 0.0 : current + _kStep;

      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollLeft() {
    if (!_scrollController.hasClients) return;
    final target = (_scrollController.offset - _kStep).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _scrollRight() {
    if (!_scrollController.hasClients) return;
    final target = (_scrollController.offset + _kStep).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  String _formatTimeAgo(DateTime? dt) {
    if (dt == null) return 'recently';
    final diff = DateTime.now().difference(dt);
    if (diff.inDays >= 30) {
      return DateFormat('dd MMM yyyy').format(dt.toLocal());
    } else if (diff.inDays >= 1) {
      return '${diff.inDays} ${diff.inDays == 1 ? 'day' : 'days'} ago';
    } else if (diff.inHours >= 1) {
      return '${diff.inHours} ${diff.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (diff.inMinutes >= 1) {
      return '${diff.inMinutes} mins ago';
    }
    return 'just now';
  }

  @override
  Widget build(BuildContext context) {
    final testimonialsAsync = ref.watch(testimonialsProvider);
    final testimonials = testimonialsAsync.value ?? [];

    final isMobile = LayoutUtils.isMobileOrTablet(context);

    return Container(
      key: _sectionKey,
      color: const Color(0xFFF3F8FF), // .rv background #F3F8FF
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 48,
        vertical: isMobile ? 40 : 64, // var(--section) 64px
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Decorative top-right circle (.rv::before)
          Positioned(
            right: isMobile ? -100 : -120,
            top: isMobile ? -100 : -140,
            child: IgnorePointer(
              child: Container(
                width: isMobile ? 300 : 520,
                height: isMobile ? 300 : 520,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x8CD6E8FC), // rgba(214,232,252,.55)
                ),
              ),
            ),
          ),

          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section Header (.hd)
                  if (isMobile) ...[
                    // Mobile Header: Column layout
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RECENT TASKS',
                          style: ReferralFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.2,
                            color: const Color(0xFF0874F8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        RichText(
                          text: TextSpan(
                            style: ReferralFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                              color: const Color(0xFF07134A),
                            ),
                            children: const [
                              TextSpan(text: 'See what people are \n'),
                              TextSpan(
                                text: 'getting done',
                                style: TextStyle(color: Color(0xFF025FE0)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Real tasks posted by people in your community.',
                          style: ReferralFonts.roboto(
                            fontSize: 15,
                            color: const Color(0xFF66728A),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildViewAllTasksButton(context),
                      ],
                    ),
                  ] else ...[
                    // Desktop Header: Row layout with right-aligned "View all tasks"
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'RECENT TASKS',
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
                                    fontSize: 38,
                                    fontWeight: FontWeight.w700,
                                    height: 1.15,
                                    letterSpacing: -0.5,
                                    color: const Color(0xFF07134A),
                                  ),
                                  children: const [
                                    TextSpan(text: 'See what people are '),
                                    TextSpan(
                                      text: 'getting done',
                                      style: TextStyle(
                                        color: Color(0xFF025FE0),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Real tasks posted by people in your community.',
                                style: ReferralFonts.roboto(
                                  fontSize: 17,
                                  height: 1.5,
                                  color: const Color(0xFF66728A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: AppDimens.md),
                        Padding(
                          padding: const EdgeInsets.only(top: 28),
                          child: _buildViewAllTasksButton(context),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 28),

                  // Carousel (.car)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: SizedBox(
                      height: 240,
                      child: testimonialsAsync.isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF0874F8),
                              ),
                            )
                          : testimonials.isEmpty
                          ? const Center(
                              child: Text(
                                'No customer reviews yet.',
                                style: TextStyle(
                                  color: Color(0xFF66728A),
                                  fontSize: 14,
                                ),
                              ),
                            )
                          : MouseRegion(
                              onEnter: (_) => setState(() => _isHovered = true),
                              onExit: (_) => setState(() => _isHovered = false),
                              child: Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    height: 240,
                                    child: ListView.separated(
                                      controller: _scrollController,
                                      scrollDirection: Axis.horizontal,
                                      physics: const BouncingScrollPhysics(),
                                      itemCount: testimonials.length > 3
                                          ? _kVirtualCount
                                          : testimonials.length,
                                      separatorBuilder: (context, index) =>
                                          const SizedBox(width: _kCardSpacing),
                                      itemBuilder: (context, index) {
                                        final r =
                                            testimonials[index %
                                                testimonials.length];

                                        final loc =
                                            (r.location != null &&
                                                r.location!.trim().isNotEmpty)
                                            ? r.location!.trim()
                                            : null;

                                        final cost =
                                            (r.budget != null &&
                                                r.budget!.trim().isNotEmpty)
                                            ? r.budget!.trim()
                                            : null;

                                        final itemTitle =
                                            (r.title != null &&
                                                r.title!.trim().isNotEmpty)
                                            ? r.title!.trim()
                                            : (r.jobTitle.trim().isNotEmpty
                                                  ? r.jobTitle.trim()
                                                  : null);

                                        final categoryName =
                                            r.jobTitle.trim().isNotEmpty
                                            ? r.jobTitle.trim()
                                            : null;

                                        return Center(
                                          child: ReviewCard(
                                            rating: r.rating,
                                            review: r.comment ?? '',
                                            avatarUrl: r.seekerAvatarUrl ?? '',
                                            name: r.seekerName.isNotEmpty
                                                ? r.seekerName
                                                : 'Customer',
                                            category: categoryName,
                                            title: itemTitle,
                                            location: loc,
                                            price: cost,
                                            timeAgo: _formatTimeAgo(
                                              r.createdAt,
                                            ),
                                            onTap: () => context.go(
                                              RouteNames.browseServices,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  if (testimonials.length > 3) ...[
                                    Positioned(
                                      left: isMobile ? 4 : -16,
                                      child: ArrowButton(
                                        icon: Icons.chevron_left,
                                        onTap: _scrollLeft,
                                      ),
                                    ),
                                    Positioned(
                                      right: isMobile ? 4 : -16,
                                      child: ArrowButton(
                                        icon: Icons.chevron_right,
                                        onTap: _scrollRight,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewAllTasksButton(BuildContext context) {
    return _ViewAllTasksButton(
      onTap: () => context.go(RouteNames.browseServices),
    );
  }
}

class _ViewAllTasksButton extends StatefulWidget {
  final VoidCallback onTap;
  const _ViewAllTasksButton({required this.onTap});

  @override
  State<_ViewAllTasksButton> createState() => _ViewAllTasksButtonState();
}

class _ViewAllTasksButtonState extends State<_ViewAllTasksButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return SelectionContainer.disabled(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'View all tasks',
                style: ReferralFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _isHovered
                      ? const Color(0xFF065FCC)
                      : const Color(0xFF0874F8),
                  decoration: _isHovered
                      ? TextDecoration.underline
                      : TextDecoration.none,
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                transform: Matrix4.translationValues(_isHovered ? 4 : 0, 0, 0),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: _isHovered
                      ? const Color(0xFF065FCC)
                      : const Color(0xFF0874F8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
