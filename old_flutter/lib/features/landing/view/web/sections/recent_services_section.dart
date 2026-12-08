import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_role_selector.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/jobs_query_params.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/jobs_provider.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/task_card.dart';

class RecentServicesSection extends ConsumerStatefulWidget {
  final VoidCallback? onViewAll;
  const RecentServicesSection({super.key, this.onViewAll});

  @override
  ConsumerState<RecentServicesSection> createState() =>
      _RecentServicesSectionState();
}

class _RecentServicesSectionState extends ConsumerState<RecentServicesSection> {
  final _controller = ScrollController();
  static const double _desktopCardWidth = 280.0;
  static const double _mobileCardWidth = 270.0;
  static const double _cardHeight = 200.0;
  static const double _cardSpacing = 16.0;
  static const int _kVirtualCount = 1000;

  bool _isMobileWidth(BuildContext context) =>
      MediaQuery.sizeOf(context).width <= 700;

  double _currentCardWidth(BuildContext context) =>
      _isMobileWidth(context) ? _mobileCardWidth : _desktopCardWidth;

  double get _scrollStep {
    if (!mounted) return _desktopCardWidth + _cardSpacing;
    return _currentCardWidth(context) + _cardSpacing;
  }

  bool _canScrollLeft = false;
  bool _canScrollRight = true;
  bool _isHovered = false;
  Timer? _autoScrollTimer;

  // Dummy data kept for reference (do not remove)
  // static final List<JobModel> _dummyTasks = [
  //   JobModel(
  //     id: 'dummy-tax-returns',
  //     category: 'Tax Agent',
  //     budget: '\$100',
  //     title: 'Tax returns',
  //     description: 'need to do my tax return',
  //     location: 'J. Cullinane',
  //     time: '3 days ago',
  //   ),
  //   JobModel(
  //     id: 'dummy-carpentry',
  //     category: 'Carpentry',
  //     budget: '\$200',
  //     title: 'maruf',
  //     description: 'need to do my tax return',
  //     location: 'VIC',
  //     time: '3 days ago',
  //   ),
  //   JobModel(
  //     id: 'dummy-accountants',
  //     category: 'Accountants',
  //     budget: '\$233',
  //     title: 'IIII',
  //     description: 'need to do my tax return',
  //     location: 'Cleveland',
  //     time: '3 days ago',
  //   ),
  //   JobModel(
  //     id: 'dummy-cleaning',
  //     category: 'Domestic Cleaning',
  //     budget: '\$160',
  //     title: 'cleaning',
  //     description: 'need to do my tax return',
  //     location: 'Parramatta',
  //     time: '3 days ago',
  //   ),
  // ];

  @override
  void initState() {
    super.initState();
    _controller.addListener(_updateScrollButtons);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startAutoScroll());
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_controller.hasClients || _isHovered) return;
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
      _controller.offset + _scrollStep,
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
    // Enabled jobsProvider for Recent/Currently posted services
    final jobsAsync = ref.watch(
      jobsProvider(JobsQueryParams(limit: AppConstants.defaultLimitSize)),
    );
    final tasks = jobsAsync.value?.items ?? [];
    // final tasks = _dummyTasks;

    final authAsync = ref.watch(authViewmodelProvider);
    final isAuthenticated = authAsync.value?.isAuthenticated ?? false;
    final isProvider = authAsync.value?.authResponse?.user.role == 'provider';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updateScrollButtons();
    });

    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    final isCompactScreen = _isMobileWidth(context);
    final cardWidth = _currentCardWidth(context);
    final trackHeight = isCompactScreen ? 224.0 : 256.0;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: (isMobileOrTablet)
            ? AppDimens.md
            : AppDimens.screenVPadding,
        vertical: (isMobileOrTablet) ? AppDimens.mdLg : 40,
      ),
      color: AppColors.primaryLight,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'RECENT TASKS',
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
                    fontSize: isMobileOrTablet ? 28 : 38,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF07134A),
                    letterSpacing: -0.5,
                    height: 1.15,
                  ),
                  children: const [
                    TextSpan(text: 'Currently Posted '),
                    TextSpan(
                      text: 'Services',
                      style: TextStyle(color: Color(0xFF025FE0)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tasks posted by people near you',
                style: ReferralFonts.roboto(
                  fontSize: isMobileOrTablet ? 15 : 17,
                  color: const Color(0xFF66728A),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppDimens.xl2),

              // Carousel + arrow buttons
              if (jobsAsync.isLoading && jobsAsync.value == null)
                const SizedBox(
                  height: 250,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (jobsAsync.hasError && tasks.isEmpty)
                SizedBox(
                  height: 250,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Failed to load tasks',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: () => ref.invalidate(jobsProvider),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (tasks.isEmpty)
                const SizedBox(
                  height: 250,
                  child: Center(child: Text('No tasks available.')),
                )
              else
                MouseRegion(
                  onEnter: (_) => setState(() => _isHovered = true),
                  onExit: (_) => setState(() => _isHovered = false),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      // Horizontally scrolling cards
                      SizedBox(
                        height: trackHeight,
                        child: ListView.builder(
                          controller: _controller,
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          itemCount: tasks.length > 3
                              ? _kVirtualCount
                              : tasks.length,
                          itemBuilder: (context, index) {
                            final job = tasks[index % tasks.length];
                            return Padding(
                              padding: const EdgeInsets.only(
                                right: _cardSpacing,
                              ),
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: SizedBox(
                                  width: cardWidth,
                                  height: _cardHeight,
                                  child: TaskCard(
                                  title: job.title,
                                  description: job.description,
                                  category: job.category,
                                  location: job.location,
                                  budget: job.budget,
                                  timeAgo: job.time,
                                  useRecentServicesStyle: true,
                                  onTap: () {
                                    if (!isAuthenticated) {
                                      context.go(
                                        RouteNames.login,
                                        extra: <String, dynamic>{
                                          'initialRole': AuthRole.provider,
                                          'redirectTo': RouteNames
                                              .providerFeedDetails
                                              .replaceFirst(':feedId', job.id),
                                        },
                                      );
                                    } else if (isProvider) {
                                      context.go(
                                        RouteNames.providerFeedDetails
                                            .replaceFirst(':feedId', job.id),
                                      );
                                    } else {
                                      context.go(
                                        RouteNames.taskPreview.replaceFirst(
                                          ':taskId',
                                          job.id,
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ),
                            );
                          },
                        ),
                      ),

                      // Left arrow
                      Positioned(
                        left: (isMobileOrTablet || isCompactScreen) ? 4 : -16,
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

                      // Right arrow
                      Positioned(
                        right: (isMobileOrTablet || isCompactScreen) ? 4 : -16,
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

              if (tasks.isNotEmpty) ...[
                const SizedBox(height: AppDimens.xl2),

                // View All button — centered
                Center(
                  child: SizedBox(
                    width: (isMobileOrTablet) ? double.infinity : null,
                    child: OutlinedButton.icon(
                      onPressed:
                          widget.onViewAll ??
                          () => context.go(RouteNames.browseServices),
                      icon: const Icon(
                        Icons.arrow_forward,
                        color: Color(0xFF0874F8),
                        size: 16,
                      ),
                      iconAlignment: IconAlignment.end,
                      label: const Text(
                        'View all tasks',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0874F8),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 39),
                        side: const BorderSide(
                          width: 0.67,
                          color: Color(0xFF0874F8),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 19),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                        backgroundColor: AppColors.surface,
                      ),
                    ),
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
