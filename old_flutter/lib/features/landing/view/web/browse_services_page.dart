import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/jobs_query_params.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/widgets/filter_box.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/category_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/filter_text_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/section_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/task_card.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_role_selector.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/job_model.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/jobs_provider.dart';

class BrowseServicesPage extends ConsumerStatefulWidget {
  final String? initialSearch;
  final String? initialLocationText;
  final String? initialCategoryId;
  final String? initialCategoryName;

  const BrowseServicesPage({
    super.key,
    this.initialSearch,
    this.initialLocationText,
    this.initialCategoryId,
    this.initialCategoryName,
  });

  @override
  ConsumerState<BrowseServicesPage> createState() => _BrowseServicesPageState();
}

class _BrowseServicesPageState extends ConsumerState<BrowseServicesPage> {
  late JobsQueryParams _params;
  String _selectedCategoryId = '';
  String _selectedPriceRange = '';
  String _selectedCategoryName = '';
  final _searchController = TextEditingController();
  final _locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialSearch ?? '';
    _locationController.text = widget.initialLocationText ?? '';
    _selectedCategoryId = widget.initialCategoryId ?? '';
    _selectedCategoryName = widget.initialCategoryName ?? '';
    _params = JobsQueryParams(
      search: widget.initialSearch,
      locationText: widget.initialLocationText,
      categoryId: widget.initialCategoryId,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // ── Price range helpers ───────────────────────────────────────────────────
  static (double?, double?) _parsePriceRange(String range) {
    switch (range) {
      case r'Under $100':
        return (null, 100.0);
      case r'$100 - $200':
        return (100.0, 200.0);
      case r'$200 - $400':
        return (200.0, 400.0);
      case r'Over $400':
        return (400.0, null);
      default:
        return (null, null);
    }
  }

  void _applyFilters() {
    final (minPrice, maxPrice) = _parsePriceRange(_selectedPriceRange);
    final search = _searchController.text.trim();
    final location = _locationController.text.trim();
    setState(() {
      _params = JobsQueryParams(
        search: search.isEmpty ? null : search,
        locationText: location.isEmpty ? null : location,
        categoryId: _selectedCategoryId.isEmpty ? null : _selectedCategoryId,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );
    });
  }

  static const _priceRanges = [
    'All',
    r'Under $100',
    r'$100 - $200',
    r'$200 - $400',
    r'Over $400',
  ];

  int _visibleCount = 9;

  List<JobModel> _applyClientSideFilters(List<JobModel> items) {
    // Server already filters by categoryId — no client-side category filtering needed.
    return items;
  }

  // Height of the sticky filter bar
  static const double _filterBarHeight = 80.0;

  @override
  Widget build(BuildContext context) {
    final authAsync = ref.watch(authViewmodelProvider);
    final isProvider = authAsync.value?.authResponse?.user.role == 'provider';
    final isAuthenticated = authAsync.value?.isAuthenticated ?? false;
    final homeRoute = isProvider
        ? RouteNames.providerHome
        : isAuthenticated
        ? RouteNames.seekerHome
        : RouteNames.landing;

    final jobsAsync = ref.watch(jobsProvider(_params));
    final allItems = jobsAsync.value?.items ?? [];
    final total = jobsAsync.value?.total ?? 0;

    final filtered = _applyClientSideFilters(allItems);
    final visible = filtered.take(_visibleCount).toList();
    final hasMore = _visibleCount < filtered.length || filtered.length < total;
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentLocation = GoRouterState.of(context).uri.path;

    final mainSidebar = Sidebar(
      currentLocation: currentLocation,
      items: AppConstants.guestSidebarItems,
      isMobileOrTablet: isMobileOrTablet,
      showUserInfo: false,
    );
    return Scaffold(
      backgroundColor: AppColors.background,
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
          // Auth-aware nav bar
          if (isProvider)
            const LoggedInNavBar(role: NavBarRole.provider)
          else if (isAuthenticated)
            const LoggedInNavBar(role: NavBarRole.seeker)
          else
            const WebNavBar(),
          Expanded(
            // CustomScrollView lets us mix normal slivers with
            // a pinned SliverPersistentHeader for the sticky filter bar.
            child: CustomScrollView(
              slivers: [
                // ── Title section ──────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: (isMobileOrTablet)
                          ? AppDimens.md
                          : AppDimens.pageHPadding,
                      vertical: (isMobileOrTablet)
                          ? AppDimens.lg
                          : AppDimens.xl2,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppDimens.landingMaxWidth,
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: SectionHeader(
                            alignment: CrossAxisAlignment.start,
                            title: 'Browse Services',
                            subtitle: 'Tasks posted by people near you',
                            showBackButton: !isMobileOrTablet,
                            onBack: () => context.canPop()
                                ? context.pop()
                                : context.go(homeRoute),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Sticky filter bar ──────────────────────────────────────
                if (!isMobileOrTablet)
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _FilterBarDelegate(
                      height: _filterBarHeight,
                      child: Container(
                        color: AppColors.background,
                        // padding: const EdgeInsets.symmetric(
                        //   horizontal: AppDimens.pageHPadding,
                        //   vertical: AppDimens.sm,
                        // ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppDimens.landingMaxWidth,
                            ),
                            child: Row(
                              children: [
                                // Search
                                Expanded(
                                  flex: 3,
                                  child: FilterBox(
                                    child: FilterTextField(
                                      controller: _searchController,
                                      hint: 'Search',
                                      prefixIcon: Icon(
                                        Icons.search,
                                        color: AppColors.textHint,
                                        size: 20,
                                      ),
                                      onSubmitted: (_) => _applyFilters(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppDimens.md),

                                // Location
                                Expanded(
                                  flex: 2,
                                  child: FilterBox(
                                    child: FilterTextField(
                                      controller: _locationController,
                                      hint: 'Location',
                                      prefixIcon: Icon(
                                        Icons.location_on_outlined,
                                        color: AppColors.textHint,
                                        size: 20,
                                      ),
                                      onSubmitted: (_) => _applyFilters(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppDimens.md),

                                // Category dropdown
                                Expanded(
                                  flex: 2,
                                  child: SizedBox(
                                    height: 52,
                                    child: CustomPaginatedComboBox(
                                      hintText: 'Category',
                                      selectedValue: _selectedCategoryId.isEmpty
                                          ? null
                                          : _selectedCategoryId,
                                      initialLabel:
                                          _selectedCategoryName.isEmpty
                                          ? null
                                          : _selectedCategoryName,
                                      border: BorderSide(
                                        color: AppColors.cardBorder,
                                        width: 1,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppDimens.md,
                                      ),
                                      dropdownBorder: Border.all(
                                        color: AppColors.cardBorder,
                                        width: 1,
                                      ),
                                      fetchPage: (page) async {
                                        final response = await ref.read(
                                          categoryPageProvider(page).future,
                                        );
                                        return response.items.map((c) {
                                          return DropdownMenuItem<String>(
                                            value: c.value,
                                            child: Text(c.level),
                                          );
                                        }).toList();
                                      },
                                      onChanged: (index, selectedItem) {
                                        setState(() {
                                          _selectedCategoryId =
                                              selectedItem.value ?? '';
                                          _selectedCategoryName =
                                              (selectedItem.child as Text)
                                                  .data ??
                                              '';
                                        });
                                        _applyFilters();
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppDimens.md),

                                // Price range dropdown
                                Expanded(
                                  flex: 2,
                                  child: FilterBox(
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        isExpanded: true,
                                        value: _selectedPriceRange.isEmpty
                                            ? null
                                            : _selectedPriceRange,
                                        hint: Text(
                                          'Price range',
                                          style: TextStyle(
                                            color: AppColors.textHint,
                                            fontSize: AppDimens.fontMd,
                                          ),
                                        ),
                                        icon: Icon(
                                          Icons.keyboard_arrow_down,
                                          color: AppColors.textHint,
                                        ),
                                        items: _priceRanges
                                            .map(
                                              (p) => DropdownMenuItem(
                                                value: p,
                                                child: Text(p),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (v) {
                                          setState(
                                            () => _selectedPriceRange = v ?? '',
                                          );
                                          _applyFilters();
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // ── Task grid (SliverGrid) ─────────────────────────────────
                if (jobsAsync.isLoading && filtered.isEmpty)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (jobsAsync.hasError && filtered.isEmpty)
                  SliverFillRemaining(
                    child: Center(child: Text('Error loading tasks')),
                  )
                else if (filtered.isEmpty)
                  const SliverFillRemaining(
                    child: Center(child: Text('No tasks found.')),
                  )
                else
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: (isMobileOrTablet)
                            ? AppDimens.md
                            : AppDimens.pageHPadding,
                        vertical: (isMobileOrTablet)
                            ? AppDimens.lg
                            : AppDimens.xl,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppDimens.landingMaxWidth,
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final cols = (isMobileOrTablet) ? 1 : 3;
                              final spacing = AppDimens.md;
                              final itemWidth =
                                  (constraints.maxWidth -
                                      spacing * (cols - 1)) /
                                  cols;
                              return SizedBox(
                                width: constraints.maxWidth,
                                child: Wrap(
                                  spacing: spacing,
                                  runSpacing: spacing,
                                  alignment: WrapAlignment.start,
                                  children: visible
                                      .map(
                                        (job) => SizedBox(
                                          width: itemWidth,
                                          child: TaskCard(
                                            category: job.category,
                                            budget: job.budget,
                                            title: job.title,
                                            description: job.description,
                                            location: job.location,
                                            timeAgo: job.time,
                                            onTap: () {
                                              if (!isAuthenticated) {
                                                context.go(
                                                  RouteNames.login,
                                                  extra: <String, dynamic>{
                                                    'initialRole':
                                                        AuthRole.provider,
                                                    'redirectTo': RouteNames
                                                        .providerFeedDetails
                                                        .replaceFirst(
                                                          ':feedId',
                                                          job.id,
                                                        ),
                                                  },
                                                );
                                              } else if (isProvider) {
                                                context.go(
                                                  RouteNames.providerFeedDetails
                                                      .replaceFirst(
                                                        ':feedId',
                                                        job.id,
                                                      ),
                                                );
                                              } else {
                                                context.go(
                                                  RouteNames
                                                      .seekerServiceDetails
                                                      .replaceFirst(
                                                        ':id',
                                                        job.id,
                                                      ),
                                                );
                                              }
                                            },
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),

                // ── View More button ───────────────────────────────────────
                if (hasMore && !jobsAsync.isLoading)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppDimens.xl2),
                      child: Center(
                        child: SizedBox(
                          width: (isMobileOrTablet) ? double.infinity : null,
                          child: OutlinedButton.icon(
                            onPressed: () => setState(() {
                              _visibleCount += 9;
                              if (_visibleCount >
                                  (jobsAsync.value?.total ?? 0)) {
                                _params = _params.copyWith(
                                  limit: _visibleCount,
                                );
                              }
                            }),
                            icon: const Icon(Icons.chevron_right, size: 18),
                            iconAlignment: IconAlignment.end,
                            label: const Text('View More'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textPrimary,
                              side: BorderSide(color: AppColors.cardBorder),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.xl,
                                vertical: AppDimens.md,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radiusFull,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // ── Footer ─────────────────────────────────────────────────
                const SliverToBoxAdapter(child: WebFooter()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Delegate for the pinned sticky filter bar.
class _FilterBarDelegate extends SliverPersistentHeaderDelegate {
  final double height;
  final Widget child;

  const _FilterBarDelegate({required this.height, required this.child});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => child;

  @override
  bool shouldRebuild(_FilterBarDelegate oldDelegate) =>
      oldDelegate.height != height || oldDelegate.child != child;
}
