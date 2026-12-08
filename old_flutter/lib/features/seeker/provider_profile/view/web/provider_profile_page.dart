import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/get_provider_detail/get_provider_detail_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/get_provider_reviews/provider_review.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/view/web/dialog/book_provider.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/viewmodel/provider_repository.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/viewmodel/provider_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/star_rating.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

class ProviderProfilePage extends ConsumerStatefulWidget {
  final String providerId;
  final bool showNavBar;
  final bool showFooter;

  const ProviderProfilePage({
    super.key,
    required this.providerId,
    this.showNavBar = true,
    this.showFooter = true,
  });

  @override
  ConsumerState<ProviderProfilePage> createState() =>
      _ProviderProfilePageState();
}

class _ProviderProfilePageState extends ConsumerState<ProviderProfilePage> {
  List<ProviderReview> _reviews = [];
  bool _reviewsLoading = true;
  String? _reviewsError;
  int _reviewsPage = 1;
  static const int _reviewsLimit = AppConstants.defaultLimitSize;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews({int page = 1}) async {
    if (!mounted) return;
    setState(() {
      _reviewsLoading = true;
      _reviewsError = null;
      _reviewsPage = page;
    });
    try {
      final reviews = await ref
          .read(providerRepositoryProvider)
          .getProviderReviews(
            providerId: widget.providerId,
            page: page,
            limit: _reviewsLimit,
          );
      if (mounted) setState(() => _reviews = reviews);
    } catch (e) {
      debugPrint('Reviews load error: $e');
      if (mounted) setState(() => _reviewsError = e.toString());
    } finally {
      if (mounted) setState(() => _reviewsLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(providerDetailProvider(widget.providerId));
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentLocation = GoRouterState.of(context).uri.path;

    final authAsync = ref.watch(authViewmodelProvider);
    final isProvider = authAsync.value?.authResponse?.user.role == 'provider';
    final isSeeker = authAsync.value?.authResponse?.user.role == 'seeker';

    final mainSidebar = Sidebar(
      currentLocation: currentLocation,
      items: (isSeeker)
          ? [
              SidebarItem(
                'Request a Service',
                "assets/icons/ros_icon.svg",
                RouteNames.postTask,
              ),
              ...AppConstants.seekerSidebarItems,
            ]
          : (isProvider)
          ? AppConstants.providerSidebarItems
          : AppConstants.adminSidebarItems,
      isMobileOrTablet: isMobileOrTablet,
    );
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: isMobileOrTablet
          ? Drawer(
              elevation: 0,
              shape: const RoundedRectangleBorder(),
              width: screenWidth,
              child: mainSidebar,
            )
          : null,
      body: Column(
        children: [
          if (widget.showNavBar) ...[
            Builder(
              builder: (scaffoldContext) {
                if (isProvider) {
                  return LoggedInNavBar(
                    role: NavBarRole.provider,
                    onMenuPressed: () =>
                        Scaffold.of(scaffoldContext).openDrawer(),
                  );
                } else if (isSeeker) {
                  return LoggedInNavBar(
                    role: NavBarRole.seeker,
                    onMenuPressed: () =>
                        Scaffold.of(scaffoldContext).openDrawer(),
                  );
                } else {
                  return WebNavBar(
                    onMenuPressed: () =>
                        Scaffold.of(scaffoldContext).openDrawer(),
                  );
                }
              },
            ),
          ],
          Expanded(
            child: asyncData.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Text(
                  'Failed to load provider: $e',
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
              data: (response) {
                if (response == null) {
                  return const Center(child: Text('Provider not found.'));
                }
                final provider = response.data;
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      _ProfileHeader(provider: provider),
                      _ProfileBody(
                        provider: provider,
                        reviews: _reviews,
                        reviewsLoading: _reviewsLoading,
                        reviewsError: _reviewsError,
                        reviewsPage: _reviewsPage,
                        reviewsLimit: _reviewsLimit,
                        onPageChanged: (p) => _loadReviews(page: p),
                      ),
                      if (widget.showFooter) const WebFooter(),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Reusable Responsive Component Wrapper ────────────────────────────────────

class _ResponsiveSection extends StatefulWidget {
  final String title;
  final Widget child;
  final bool showTitleOnWeb;
  final bool hasBorderOnWeb;

  const _ResponsiveSection({
    required this.title,
    required this.child,
    this.showTitleOnWeb = true,
    this.hasBorderOnWeb = true,
  });

  @override
  State<_ResponsiveSection> createState() => _ResponsiveSectionState();
}

class _ResponsiveSectionState extends State<_ResponsiveSection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppDimens.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimens.xl),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.textPrimary,
                    size: 26,
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(
                top: AppDimens.sm,
                bottom: AppDimens.md,
              ),
              child: widget.child,
            ),
            crossFadeState: _isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      );
    }

    // Web View Layout
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showTitleOnWeb) ...[
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimens.md),
        ],
        if (widget.hasBorderOnWeb)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppDimens.md),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.primary),
              borderRadius: BorderRadius.circular(AppDimens.sm),
            ),
            child: widget.child,
          )
        else
          widget.child,
      ],
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _ProfileHeader extends StatelessWidget {
  final GetProviderDetailResponseData provider;
  const _ProfileHeader({required this.provider});

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    return Container(
      width: double.infinity,
      color: AppColors.primaryLight.withOpacity(0.3),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppDimens.md : AppDimens.pageHPadding,
        vertical: isMobile ? AppDimens.xl : AppDimens.xl3,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Flex(
            direction: isMobile ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: isMobile
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              // Avatar
              CircleAvatar(
                radius: isMobile ? 50 : 60,
                backgroundColor: Colors.grey.shade300,
                backgroundImage: provider.avatarUrlString.isNotEmpty
                    ? NetworkImage(provider.avatarUrlString)
                    : null,
                child: provider.avatarUrlString.isEmpty
                    ? Text(
                        provider.name.isNotEmpty
                            ? provider.name[0].toUpperCase()
                            : '?',
                        style: TextStyle(
                          fontSize: isMobile ? 26 : 32,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      )
                    : null,
              ),
              SizedBox(
                width: isMobile ? 0 : AppDimens.xl2,
                height: isMobile ? AppDimens.lg : 0,
              ),

              // Info
              Expanded(
                flex: isMobile ? 0 : 1,
                child: Column(
                  crossAxisAlignment: isMobile
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: isMobile
                          ? MainAxisAlignment.center
                          : MainAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Text(
                            provider.name,
                            textAlign: isMobile
                                ? TextAlign.center
                                : TextAlign.start,
                            style: TextStyle(
                              fontSize: isMobile ? 22 : 28,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (provider.categories.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        provider.categories.join(', '),
                        textAlign: isMobile
                            ? TextAlign.center
                            : TextAlign.start,
                        style: const TextStyle(
                          fontSize: AppDimens.fontMd,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppDimens.md),

                    // Rating + Country Row
                    _ProfileMetrics(provider: provider),

                    // const SizedBox(height: AppDimens.md),
                    // if (provider.email.isNotEmpty)
                    //   Row(
                    //     mainAxisAlignment: isMobile
                    //         ? MainAxisAlignment.center
                    //         : MainAxisAlignment.start,
                    //     children: [
                    //       const Text(
                    //         'Email: ',
                    //         style: TextStyle(
                    //           fontSize: AppDimens.fontSm,
                    //           fontWeight: FontWeight.w600,
                    //           color: AppColors.textPrimary,
                    //         ),
                    //       ),
                    //       Text(
                    //         provider.email,
                    //         style: const TextStyle(
                    //           fontSize: AppDimens.fontSm,
                    //           color: AppColors.textSecondary,
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // if (provider.phoneString.isNotEmpty) ...[
                    //   const SizedBox(height: 4),
                    //   Row(
                    //     mainAxisAlignment: isMobile
                    //         ? MainAxisAlignment.center
                    //         : MainAxisAlignment.start,
                    //     children: [
                    //       const Text(
                    //         'Mobile: ',
                    //         style: TextStyle(
                    //           fontSize: AppDimens.fontSm,
                    //           fontWeight: FontWeight.w600,
                    //           color: AppColors.textPrimary,
                    //         ),
                    //       ),
                    //       Text(
                    //         provider.phoneString,
                    //         style: const TextStyle(
                    //           fontSize: AppDimens.fontSm,
                    //           color: AppColors.textSecondary,
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ],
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

// ─── Body ─────────────────────────────────────────────────────────────────────

class _ProfileBody extends StatelessWidget {
  final GetProviderDetailResponseData provider;
  final List<ProviderReview> reviews;
  final bool reviewsLoading;
  final String? reviewsError;
  final int reviewsPage;
  final int reviewsLimit;
  final ValueChanged<int> onPageChanged;

  const _ProfileBody({
    required this.provider,
    required this.reviews,
    required this.reviewsLoading,
    this.reviewsError,
    required this.reviewsPage,
    required this.reviewsLimit,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    if (isMobile) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.md,
          vertical: AppDimens.xl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimens.landingMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AboutSection(description: provider.description),
                const SizedBox(height: AppDimens.xl2),
                _SkillSection(categories: provider.categories),
                const SizedBox(height: AppDimens.xl2),
                _PricingSection(provider: provider),
                const SizedBox(height: AppDimens.xl2),
                _StatsSection(provider: provider),
                const SizedBox(height: AppDimens.xl2),
                PrimaryButton(
                  label: 'Book',
                  prefixIcon: Icons.bookmark_border,
                  onPressed: () =>
                      showBookProviderDialog(context, providerId: provider.id),
                  height: 48,
                ),
                const SizedBox(height: AppDimens.xl2),
                _EmployeesSection(employees: provider.employees),
                const SizedBox(height: AppDimens.xl2),
                _ReviewsSection(
                  reviews: reviews,
                  loading: reviewsLoading,
                  error: reviewsError,
                  currentPage: reviewsPage,
                  limit: reviewsLimit,
                  onPageChanged: onPageChanged,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Default Web Layout (Side-by-side Columns)
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.pageHPadding,
        vertical: AppDimens.xl3,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Column (2/3 width)
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.only(right: AppDimens.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _AboutSection(description: provider.description),
                      const SizedBox(height: AppDimens.xl2),
                      _SkillSection(categories: provider.categories),
                      const SizedBox(height: AppDimens.xl2),
                      _EmployeesSection(employees: provider.employees),
                      const SizedBox(height: AppDimens.xl2),
                      _ReviewsSection(
                        reviews: reviews,
                        loading: reviewsLoading,
                        error: reviewsError,
                        currentPage: reviewsPage,
                        limit: reviewsLimit,
                        onPageChanged: onPageChanged,
                      ),
                    ],
                  ),
                ),
              ),

              // Right Column (1/3 width)
              Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.only(left: AppDimens.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PricingSection(provider: provider),
                      const SizedBox(height: AppDimens.xl),
                      PrimaryButton(
                        label: 'Book',
                        prefixIcon: Icons.bookmark_border,
                        onPressed: () => showBookProviderDialog(
                          context,
                          providerId: provider.id,
                        ),
                        height: 48,
                      ),
                      const SizedBox(height: AppDimens.xl2),
                      _StatsSection(provider: provider),
                    ],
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

// ─── About ────────────────────────────────────────────────────────────────────

class _AboutSection extends StatelessWidget {
  final String description;
  const _AboutSection({required this.description});

  @override
  Widget build(BuildContext context) {
    return _ResponsiveSection(
      title: 'About',
      showTitleOnWeb: true,
      hasBorderOnWeb: true,
      child: Text(
        description.isNotEmpty ? description : 'No description provided.',
        style: const TextStyle(
          fontSize: AppDimens.fontMd,
          color: AppColors.textSecondary,
          height: 1.6,
        ),
      ),
    );
  }
}

// ─── Skills / Categories ───────────────────────────────────────────────────────

class _SkillSection extends StatelessWidget {
  final List<String> categories;
  const _SkillSection({required this.categories});

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();

    return _ResponsiveSection(
      title: 'Skills',
      showTitleOnWeb: true,
      hasBorderOnWeb: true,
      child: Wrap(
        spacing: AppDimens.sm,
        runSpacing: AppDimens.sm,
        children: categories.map((skill) {
          return Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.md,
              vertical: AppDimens.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            ),
            child: Text(
              skill,
              style: const TextStyle(
                fontSize: AppDimens.fontSm,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Employees ────────────────────────────────────────────────────────────────

class _EmployeesSection extends StatelessWidget {
  final List<ProviderEmployee> employees;
  const _EmployeesSection({required this.employees});

  @override
  Widget build(BuildContext context) {
    if (employees.isEmpty) return const SizedBox.shrink();

    final isMobile = LayoutUtils.isMobileOrTablet(context);
    final owner = employees.where((e) => e.isOwner).firstOrNull;
    final rest = employees.where((e) => !e.isOwner).toList();

    return _ResponsiveSection(
      title: 'Employees',
      showTitleOnWeb: true,
      hasBorderOnWeb: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (owner != null) ...[
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primaryLight,
                  backgroundImage: owner.avatarUrl.isNotEmpty
                      ? NetworkImage(owner.avatarUrl)
                      : null,
                  child: owner.avatarUrl.isEmpty
                      ? const Icon(
                          Icons.person,
                          size: 36,
                          color: AppColors.primary,
                        )
                      : null,
                ),
                const SizedBox(width: AppDimens.md),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          owner.name,
                          style: const TextStyle(
                            fontSize: AppDimens.fontLg,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.person_pin,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      owner.designation.isNotEmpty
                          ? owner.designation
                          : 'Owner',
                      style: const TextStyle(
                        fontSize: AppDimens.fontSm,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppDimens.lg),
          ],
          if (rest.isNotEmpty)
            LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 16.0;
                final cardWidth = isMobile
                    ? constraints.maxWidth
                    : (constraints.maxWidth - spacing) / 2;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: rest.map((e) {
                    final initials = e.name.isNotEmpty
                        ? e.name
                              .split(' ')
                              .map((w) => w.isNotEmpty ? w[0] : '')
                              .take(2)
                              .join()
                              .toUpperCase()
                        : '?';
                    return Container(
                      width: cardWidth,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                        border: Border.all(
                          color: AppColors.cardBorder.withOpacity(0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.grey.shade200,
                            backgroundImage: e.avatarUrl.isNotEmpty
                                ? NetworkImage(e.avatarUrl)
                                : null,
                            child: e.avatarUrl.isEmpty
                                ? Text(
                                    initials,
                                    style: const TextStyle(
                                      fontSize: AppDimens.fontSm,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black54,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: AppDimens.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.name,
                                  style: const TextStyle(
                                    fontSize: AppDimens.fontMd,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  e.designation,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}

// ─── Reviews ──────────────────────────────────────────────────────────────────

class _ReviewsSection extends StatelessWidget {
  final List<ProviderReview> reviews;
  final bool loading;
  final String? error;
  final int currentPage;
  final int limit;
  final ValueChanged<int> onPageChanged;

  const _ReviewsSection({
    required this.reviews,
    required this.loading,
    this.error,
    required this.currentPage,
    required this.limit,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    final innerContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isMobile) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.thumb_up_alt_outlined,
                  color: Colors.blue.shade700,
                  size: 20,
                ),
                const SizedBox(width: AppDimens.sm),
                const Text(
                  'Reviews and Feedback',
                  style: TextStyle(
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.lg),
        ],
        if (loading)
          const Center(child: CircularProgressIndicator())
        else if (error != null)
          const Center(
            child: Text(
              'Could not load reviews.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          )
        else if (reviews.isEmpty)
          const Center(
            child: Text(
              'No reviews yet.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          )
        else ...[
          ...reviews.map((r) => _ReviewCard(review: r)),
          if (reviews.length >= limit) ...[
            const SizedBox(height: AppDimens.xl),
            _ReviewsPagination(
              currentPage: currentPage,
              onPageChanged: onPageChanged,
            ),
          ],
        ],
      ],
    );

    return _ResponsiveSection(
      title: 'Reviews',
      showTitleOnWeb: false,
      hasBorderOnWeb: false,
      child: innerContent,
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ProviderReview review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    String? formattedDate;
    if (review.createdAt != null) {
      try {
        formattedDate = DateFormat(
          'MMM dd, yyyy',
        ).format(DateTime.parse(review.createdAt!));
      } catch (_) {}
    }

    final initials = review.seekerName.isNotEmpty
        ? review.seekerName
              .split(' ')
              .map((w) => w.isNotEmpty ? w[0] : '')
              .take(2)
              .join()
              .toUpperCase()
        : '?';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: Colors.grey.shade300,
                backgroundImage: (review.seekerAvatarUrl?.isNotEmpty == true)
                    ? NetworkImage(review.seekerAvatarUrl!)
                    : null,
                child: (review.seekerAvatarUrl?.isNotEmpty == true)
                    ? null
                    : Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.black54,
                        ),
                      ),
              ),
              const SizedBox(width: 8),
              Text(
                review.seekerName,
                style: const TextStyle(
                  fontSize: AppDimens.fontSm,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (review.jobTitle?.isNotEmpty == true) ...[
            const SizedBox(height: AppDimens.sm),
            Text(
              review.jobTitle!,
              style: const TextStyle(
                fontSize: AppDimens.fontMd,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                ),
                child: Text(
                  review.rating.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              StarRating(rating: review.rating.roundToDouble(), size: 12),
              if (formattedDate != null) ...[
                const SizedBox(width: AppDimens.md),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 12,
                  color: AppColors.textHint,
                ),
                const SizedBox(width: 4),
                Text(
                  formattedDate,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
          if (review.comment?.isNotEmpty == true) ...[
            const SizedBox(height: AppDimens.sm),
            Text(
              review.comment!,
              style: const TextStyle(
                fontSize: AppDimens.fontSm,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewsPagination extends StatelessWidget {
  final int currentPage;
  final ValueChanged<int> onPageChanged;

  const _ReviewsPagination({
    required this.currentPage,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: currentPage > 1
                ? () => onPageChanged(currentPage - 1)
                : null,
            icon: const Icon(Icons.chevron_left, size: 20),
          ),
          ...List.generate(currentPage + 1, (i) {
            final page = i + 1;
            final isActive = page == currentPage;
            return GestureDetector(
              onTap: () => onPageChanged(page),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                  border: isActive
                      ? null
                      : Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  '$page',
                  style: TextStyle(
                    color: isActive ? Colors.white : AppColors.textSecondary,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    fontSize: 12,
                  ),
                ),
              ),
            );
          }),
          IconButton(
            onPressed: () => onPageChanged(currentPage + 1),
            icon: const Icon(Icons.chevron_right, size: 20),
          ),
        ],
      ),
    );
  }
}

// ─── Pricing ──────────────────────────────────────────────────────────────────

class _PricingSection extends StatelessWidget {
  final GetProviderDetailResponseData provider;
  const _PricingSection({required this.provider});

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);
    final itemSpacing = isMobile ? 12.0 : 20.0;

    return _ResponsiveSection(
      title: 'Rates',
      showTitleOnWeb: false,
      hasBorderOnWeb: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rate Per Hour',
            style: TextStyle(
              fontSize: AppDimens.fontMd,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppDimens.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _PriceItem(
                  price:
                      provider.ratePerHourWeekday == null ||
                          provider.ratePerHourWeekday == 0
                      ? "N/A"
                      : '\$${provider.ratePerHourWeekday!.toStringAsFixed(0)}',
                  label: 'Weekday',
                ),
              ),
              _VerticalDivider(horizontalMargin: itemSpacing),
              Expanded(
                child: _PriceItem(
                  price:
                      provider.ratePerHourWeekend == null ||
                          provider.ratePerHourWeekend == 0
                      ? "N/A"
                      : '\$${provider.ratePerHourWeekend!.toStringAsFixed(0)}',
                  label: 'Weekend',
                ),
              ),
              _VerticalDivider(horizontalMargin: itemSpacing),
              Expanded(
                child: _PriceItem(
                  price:
                      provider.ratePerHourHoliday == null ||
                          provider.ratePerHourHoliday == 0
                      ? "N/A"
                      : '\$${provider.ratePerHourHoliday!.toStringAsFixed(0)}',
                  label: 'Holiday',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.xl2),
          const Text(
            'Subscription Rate',
            style: TextStyle(
              fontSize: AppDimens.fontMd,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppDimens.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _PriceItem(
                  price:
                      provider.subscriptionRate1Month == null ||
                          provider.subscriptionRate1Month == 0
                      ? 'N/A'
                      : '\$${provider.subscriptionRate1Month!.toStringAsFixed(0)}',
                  label: '1 Month',
                ),
              ),
              _VerticalDivider(horizontalMargin: itemSpacing),
              Expanded(
                child: _PriceItem(
                  price:
                      provider.subscriptionRate3Months == null ||
                          provider.subscriptionRate3Months == 0
                      ? 'N/A'
                      : '\$${provider.subscriptionRate3Months!.toStringAsFixed(0)}',
                  label: '3 Months',
                ),
              ),
              _VerticalDivider(horizontalMargin: itemSpacing),
              Expanded(
                child: _PriceItem(
                  price:
                      provider.subscriptionRate6Months == null ||
                          provider.subscriptionRate6Months == 0
                      ? 'N/A'
                      : '\$${provider.subscriptionRate6Months!.toStringAsFixed(0)}',
                  label: '6 Months',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  final double horizontalMargin;
  const _VerticalDivider({this.horizontalMargin = 20.0});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 40,
      color: AppColors.cardBorder,
      margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
    );
  }
}

class _PriceItem extends StatelessWidget {
  final String price;
  final String label;

  const _PriceItem({required this.price, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          price,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

// ─── Stats ────────────────────────────────────────────────────────────────────

class _StatsSection extends StatelessWidget {
  final GetProviderDetailResponseData provider;
  const _StatsSection({required this.provider});

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _StatValue(value: '${provider.jobsDone}', label: 'Jobs Done'),
            Container(
              width: 1,
              height: 30,
              color: AppColors.cardBorder,
              margin: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 30),
            ),
            _StatValue(value: '${provider.rehired}', label: 'Rehired'),
          ],
        ),
        const SizedBox(height: AppDimens.xl2),
        Row(
          children: [
            Expanded(
              child: _ProgressBar(
                label: 'Job Success',
                percent: provider.jobSuccessRateValue?.round() ?? 0,
              ),
            ),
            SizedBox(width: isMobile ? AppDimens.md : AppDimens.xl),
            Expanded(
              child: _ProgressBar(
                label: 'Recommendation',
                percent: provider.recommendationRateValue?.round() ?? 0,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.lg),
        Row(
          children: [
            Expanded(
              child: _ProgressBar(
                label: 'On Time',
                percent: provider.onTimeRateValue?.round() ?? 0,
              ),
            ),
            SizedBox(width: isMobile ? AppDimens.md : AppDimens.xl),
            Expanded(
              child: _ProgressBar(
                label: 'On Budget',
                percent: provider.onBudgetRateValue?.round() ?? 0,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatValue extends StatelessWidget {
  final String value;
  final String label;

  const _StatValue({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final String label;
  final int percent;

  const _ProgressBar({required this.label, required this.percent});

  @override
  Widget build(BuildContext context) {
    final clamped = percent.clamp(0, 100);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$clamped%',
          style: const TextStyle(
            fontSize: AppDimens.fontMd,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 4,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: clamped / 100,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _ProfileMetrics extends StatelessWidget {
  final GetProviderDetailResponseData provider;
  const _ProfileMetrics({required this.provider});

  @override
  Widget build(BuildContext context) {
    final isCompact = LayoutUtils.isMobileOrTablet(context);

    final ratingWidget = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.sm,
            vertical: AppDimens.xxs,
          ),
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          ),
          child: Text(
            provider.avgRating?.toStringAsFixed(1) ?? "0",
            style: const TextStyle(color: Colors.white),
          ),
        ),
        const SizedBox(width: AppDimens.xs),
        StarRating(
          rating: provider.avgRating?.roundToDouble() ?? 0,
          maxStars: 5,
        ),
      ],
    );

    final countryWidget = _IconLabel(
      assetPath: "assets/images/country.png",
      label: provider.countryString,
    );

    final verifiedWidget = _IconLabel(
      assetPath: provider.isVerified
          ? "assets/images/police_check.png"
          : "assets/images/police_uncheck.png",
      label: "ID & Police ${provider.isVerified ? "Verified" : "Not Verified"}",
    );

    final certifiedWidget = _IconLabel(
      label: provider.isCertified ? "Certified" : "Not Certified",
      isSvg: true,
      assetPath: provider.isCertified
          ? "assets/icons/certified.svg"
          : "assets/icons/uncertified.svg",
    );

    // 2x2 Layout for Mobile & Tablet
    if (isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: ratingWidget),
              Expanded(child: countryWidget),
            ],
          ),
          const SizedBox(height: AppDimens.md),
          Row(
            children: [
              Expanded(child: verifiedWidget),
              Expanded(child: certifiedWidget),
            ],
          ),
        ],
      );
    }

    // Single Row Layout for Desktop
    return Row(
      spacing: AppDimens.lg,
      children: [ratingWidget, countryWidget, verifiedWidget, certifiedWidget],
    );
  }
}

class _IconLabel extends StatelessWidget {
  final dynamic assetPath;
  final String label;
  final bool isSvg;
  final bool isIconData;
  final IconData? iconData;

  const _IconLabel({
    this.assetPath,
    required this.label,
    this.isSvg = false,
    this.isIconData = false,
    this.iconData,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppDimens.xs,
      children: [
        if (isIconData)
          Icon(
            iconData ?? assetPath as IconData,
            size: AppDimens.iconMd,
            color: AppColors.textSecondary,
          )
        else if (isSvg)
          ReusableSvgImage(
            assetPath: assetPath as String,
            width: AppDimens.iconMd,
          )
        else
          Image.asset(assetPath as String, width: AppDimens.iconMd),
        Text(
          label,
          style: TextStyle(
            fontSize: AppDimens.fontLg,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
