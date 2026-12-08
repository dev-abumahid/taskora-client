import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/category_model.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/category_provider.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/skill_item.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/viewmodel/skills_provider.dart';
import 'package:service_marketplace_au_frontend/features/seeker/browse_providers/viewmodel/browse_providers_provider.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/provider_card.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/section_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

class BrowseProvidersPage extends ConsumerStatefulWidget {
  final String? initialLocationText;
  final String? initialCategoryName;
  final String? initialCategoryId;

  const BrowseProvidersPage({
    super.key,
    this.initialLocationText,
    this.initialCategoryName,
    this.initialCategoryId,
  });

  @override
  ConsumerState<BrowseProvidersPage> createState() =>
      _BrowseProvidersPageState();
}

class _BrowseProvidersPageState extends ConsumerState<BrowseProvidersPage> {
  String _pendingCategoryId = '';
  String _pendingCategoryLabel = '';
  String _pendingSkillId = '';
  String _pendingPriceRange = '';
  String _pendingSort = 'Most Popular';
  final _locationController = TextEditingController();

  static const _priceRanges = [
    'All',
    'Under \$50/hr',
    '\$50 - \$100/hr',
    '\$100 - \$150/hr',
    'Over \$150/hr',
  ];

  static const _sortOptions = [
    'Most Popular',
    'Highest Rated',
    'Lowest Price',
    'Most Reviews',
  ];

  bool get _hasActiveFilters =>
      _pendingCategoryId.isNotEmpty ||
      _pendingSkillId.isNotEmpty ||
      _locationController.text.trim().isNotEmpty ||
      (_pendingPriceRange.isNotEmpty && _pendingPriceRange != 'All');

  (double?, double?) _parsePriceRange(String range) {
    switch (range) {
      case 'Under \$50/hr':
        return (null, 50.0);
      case '\$50 - \$100/hr':
        return (50.0, 100.0);
      case '\$100 - \$150/hr':
        return (100.0, 150.0);
      case 'Over \$150/hr':
        return (150.0, null);
      default:
        return (null, null);
    }
  }

  (String, String) _parseSortOption(String sort) {
    switch (sort) {
      case 'Highest Rated':
        return ('rating', 'DESC');
      case 'Lowest Price':
        return ('price_asc', 'DESC');
      case 'Most Reviews':
        return ('review_count', 'DESC');
      default:
        return ('newest', 'DESC');
    }
  }

  void _onSearch() {
    final (minRate, maxRate) = _parsePriceRange(_pendingPriceRange);
    final (sortBy, order) = _parseSortOption(_pendingSort);
    ref
        .read(browseProvidersProvider.notifier)
        .search(
          categoryId: _pendingCategoryId,
          skillId: _pendingSkillId,
          stateFilter: _locationController.text.trim(),
          minRate: minRate,
          maxRate: maxRate,
          sortBy: sortBy,
          order: order,
        );
  }

  void _onResetFilters() {
    setState(() {
      _pendingCategoryId = '';
      _pendingCategoryLabel = '';
      _pendingSkillId = '';
      _pendingPriceRange = '';
      _locationController.clear();
    });
    _onSearch();
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialLocationText != null) {
      _locationController.text = widget.initialLocationText!;
    }
    if (widget.initialCategoryId != null &&
        widget.initialCategoryId!.isNotEmpty) {
      _pendingCategoryId = widget.initialCategoryId!;
      _pendingCategoryLabel = widget.initialCategoryName ?? '';
    } else if (widget.initialCategoryName != null &&
        widget.initialCategoryName!.isNotEmpty) {
      _pendingCategoryId = widget.initialCategoryName!;
      _pendingCategoryLabel = widget.initialCategoryName!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _onSearch());
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  double _horizontalPaddingFor(double screenWidth) {
    if (screenWidth < 600) return AppDimens.md;
    if (screenWidth < 1024) return AppDimens.lg;
    return AppDimens.pageHPadding;
  }

  Widget _pageWidth({required Widget child, EdgeInsets? extraPadding}) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _horizontalPaddingFor(screenWidth),
      ).add(extraPadding ?? EdgeInsets.zero),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authAsync = ref.watch(authViewmodelProvider);
    final isAuthenticated = authAsync.value?.isAuthenticated ?? false;
    final isProvider = authAsync.value?.authResponse?.user.role == 'provider';
    final isSeeker = authAsync.value?.authResponse?.user.role == 'seeker';

    ref.listen(authViewmodelProvider, (prev, next) {
      final wasAuth = prev?.value?.isAuthenticated ?? false;
      final isAuth = next.value?.isAuthenticated ?? false;
      if (!wasAuth && isAuth) {
        _onSearch();
      }
    });

    final browseState = ref.watch(browseProvidersProvider);
    final providers = browseState.providers;
    final hasMore = browseState.hasMore;
    final isSearching = browseState.isLoading && !browseState.isPaginationLoading;

    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompactScreen = screenWidth < 600;
    final currentLocation = GoRouterState.of(context).uri.path;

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
      backgroundColor: AppColors.background,
      drawer: isMobileOrTablet
          ? Drawer(
              elevation: 0,
              shape: const RoundedRectangleBorder(),
              width: screenWidth > 360 ? 320 : screenWidth * 0.88,
              child: mainSidebar,
            )
          : null,
      body: Column(
        children: [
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
          Expanded(
            child: CustomScrollView(
              slivers: [
                // ── Title ──────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: _pageWidth(
                    extraPadding: EdgeInsets.only(
                      top: isCompactScreen ? AppDimens.lg : AppDimens.xl2,
                      bottom: isCompactScreen ? AppDimens.smMd : AppDimens.md,
                    ),
                    child: const SectionHeader(
                      alignment: CrossAxisAlignment.start,
                      title: 'Browse Providers',
                      subtitle:
                          'Here you can find your desired service provider',
                    ),
                  ),
                ),

                // ── Filter bar (responsive: desktop row, tablet 2-col, mobile stack) ──
                SliverToBoxAdapter(
                  child: _pageWidth(
                    extraPadding: const EdgeInsets.symmetric(
                      vertical: AppDimens.sm,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;

                        final categoryBox = _WebCategoryFilterBox(
                          selectedCategoryId: _pendingCategoryId,
                          selectedCategoryLabel: _pendingCategoryLabel,
                          onSelected: (id, label) {
                            setState(() {
                              if (id != _pendingCategoryId) {
                                _pendingSkillId = '';
                              }
                              _pendingCategoryId = id;
                              _pendingCategoryLabel = label;
                            });
                          },
                          onCleared: () {
                            setState(() {
                              _pendingCategoryId = '';
                              _pendingCategoryLabel = '';
                              _pendingSkillId = '';
                            });
                          },
                        );

                        final skillBox = _buildSkillFilterBox();

                        final locationBox = _LabeledFilterBox(
                          label: 'Your Location',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 17,
                                color: AppColors.textHint,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: TextField(
                                  controller: _locationController,
                                  textInputAction: TextInputAction.search,
                                  onChanged: (_) => setState(() {}),
                                  onSubmitted: (_) => _onSearch(),
                                  style: const TextStyle(
                                    fontSize: AppDimens.fontMd,
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: 'Location',
                                    hintStyle: TextStyle(
                                      fontSize: AppDimens.fontMd,
                                      color: AppColors.textHint,
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                              if (_locationController.text.isNotEmpty)
                                MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: () {
                                      _locationController.clear();
                                      setState(() {});
                                    },
                                    child: const Padding(
                                      padding: EdgeInsets.only(left: 4),
                                      child: Icon(
                                        Icons.close,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );

                        final priceBox = _WebSelectFilterBox<String>(
                          label: 'Price',
                          hint: 'Price Range',
                          selectedValue: _pendingPriceRange.isEmpty
                              ? null
                              : _pendingPriceRange,
                          options: _priceRanges
                              .map((p) => (value: p, label: p))
                              .toList(),
                          onSelected: (val) => setState(
                            () => _pendingPriceRange = (val == 'All') ? '' : val,
                          ),
                          onCleared: () =>
                              setState(() => _pendingPriceRange = ''),
                        );

                        Widget buildSearchButton({
                          double height = 74,
                          double? btnWidth,
                        }) {
                          return PrimaryButton(
                            label: 'Search',
                            prefixIcon: Icons.search,
                            isLoading: isSearching,
                            height: height,
                            width: btnWidth,
                            color: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimens.lg,
                            ),
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusMd,
                            ),
                            fontSize: AppDimens.fontMd,
                            fontWeight: FontWeight.w600,
                            onPressed: _onSearch,
                          );
                        }

                        if (width >= 1024) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(flex: 2, child: categoryBox),
                              const SizedBox(width: AppDimens.md),
                              Expanded(flex: 2, child: skillBox),
                              const SizedBox(width: AppDimens.md),
                              Expanded(flex: 2, child: locationBox),
                              const SizedBox(width: AppDimens.md),
                              Expanded(flex: 2, child: priceBox),
                              const SizedBox(width: AppDimens.md),
                              buildSearchButton(btnWidth: 130),
                            ],
                          );
                        }

                        if (width >= 600) {
                          return Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(child: categoryBox),
                                  const SizedBox(width: AppDimens.md),
                                  Expanded(child: skillBox),
                                ],
                              ),
                              const SizedBox(height: AppDimens.md),
                              Row(
                                children: [
                                  Expanded(child: locationBox),
                                  const SizedBox(width: AppDimens.md),
                                  Expanded(child: priceBox),
                                  const SizedBox(width: AppDimens.md),
                                  buildSearchButton(btnWidth: 130),
                                ],
                              ),
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            categoryBox,
                            const SizedBox(height: AppDimens.smMd),
                            skillBox,
                            const SizedBox(height: AppDimens.smMd),
                            locationBox,
                            const SizedBox(height: AppDimens.smMd),
                            priceBox,
                            const SizedBox(height: AppDimens.smMd),
                            buildSearchButton(
                              height: 48,
                              btnWidth: double.infinity,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                // ── Sort by & Reset bar ────────────────────────────────
                SliverToBoxAdapter(
                  child: _pageWidth(
                    extraPadding: const EdgeInsets.symmetric(
                      vertical: AppDimens.sm,
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppDimens.md,
                      runSpacing: AppDimens.sm,
                      children: [
                        if (_hasActiveFilters)
                          PrimaryButton(
                            label: 'Reset Filters',
                            isOutlined: true,
                            prefixIcon: Icons.refresh,
                            width: null,
                            height: 36,
                            fontSize: AppDimens.fontSm,
                            textColor: AppColors.textSecondary,
                            borderSide: const BorderSide(
                              color: AppColors.cardBorder,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimens.smMd,
                            ),
                            onPressed: _onResetFilters,
                          )
                        else
                          const SizedBox.shrink(),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Sort by:',
                              style: TextStyle(
                                fontSize: AppDimens.fontMd,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: AppDimens.sm),
                            _WebInlineSortDropdown(
                              value: _pendingSort,
                              options: _sortOptions,
                              onChanged: (v) {
                                setState(() => _pendingSort = v);
                                _onSearch();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Provider grid / states ──────────────────────────────
                if (isSearching && providers.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 80),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (browseState.error != null && providers.isEmpty)
                  SliverToBoxAdapter(
                    child: _pageWidth(
                      extraPadding: const EdgeInsets.symmetric(vertical: 64),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 40,
                            color: AppColors.error,
                          ),
                          const SizedBox(height: AppDimens.sm),
                          const Text(
                            'Failed to load providers. Please try again.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: AppDimens.fontMd,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppDimens.md),
                          PrimaryButton(
                            label: 'Retry',
                            width: 130,
                            height: 42,
                            onPressed: _onSearch,
                          ),
                        ],
                      ),
                    ),
                  )
                else if (providers.isEmpty)
                  SliverToBoxAdapter(
                    child: _pageWidth(
                      extraPadding: const EdgeInsets.symmetric(vertical: 64),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 44,
                            color: AppColors.textHint,
                          ),
                          const SizedBox(height: AppDimens.sm),
                          const Text(
                            'No providers match your filters.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: AppDimens.fontLg,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (_hasActiveFilters) ...[
                            const SizedBox(height: AppDimens.md),
                            PrimaryButton(
                              label: 'Reset Filters',
                              isOutlined: true,
                              width: 150,
                              height: 42,
                              onPressed: _onResetFilters,
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                else
                  SliverToBoxAdapter(
                    child: _pageWidth(
                      extraPadding: const EdgeInsets.symmetric(
                        vertical: AppDimens.md,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final w = constraints.maxWidth;
                          final cols = w >= 1120
                              ? 4
                              : (w >= 840 ? 3 : (w >= 560 ? 2 : 1));
                          const spacing = AppDimens.md;
                          final cardWidth =
                              (w - spacing * (cols - 1)) / cols;

                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            alignment: WrapAlignment.start,
                            children: providers.map((p) {
                              return SizedBox(
                                width: cardWidth,
                                child: ProviderCard(
                                  width: cardWidth,
                                  providerId: p.id,
                                  name: p.name.isNotEmpty ? p.name : 'Provider',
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
                                  onViewProfile: () {
                                    if (!isAuthenticated) {
                                      context.go(RouteNames.login);
                                    } else if (isProvider) {
                                      context.go(
                                        RouteNames.providerViewProfile
                                            .replaceFirst(':providerId', p.id),
                                      );
                                    } else {
                                      context.go(
                                        RouteNames.providerProfile
                                            .replaceFirst(':providerId', p.id),
                                      );
                                    }
                                  },
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ),
                  ),

                // ── View More ──────────────────────────────────────────
                if (hasMore && providers.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _pageWidth(
                      extraPadding: const EdgeInsets.only(
                        top: AppDimens.lg,
                        bottom: AppDimens.xl2,
                      ),
                      child: Center(
                        child: PrimaryButton(
                          label: 'View More',
                          isOutlined: true,
                          postIcon: Icons.chevron_right,
                          isLoading: browseState.isPaginationLoading,
                          width: isCompactScreen ? double.infinity : 180,
                          height: 46,
                          textColor: AppColors.textPrimary,
                          borderSide: const BorderSide(
                            color: AppColors.cardBorder,
                          ),
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusFull,
                          ),
                          onPressed: () => ref
                              .read(browseProvidersProvider.notifier)
                              .loadMore(),
                        ),
                      ),
                    ),
                  ),

                // ── Footer ─────────────────────────────────────────────
                const SliverToBoxAdapter(child: WebFooter()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillFilterBox() {
    if (_pendingCategoryId.trim().isEmpty) {
      return const _LabeledFilterBox(
        label: 'Skill',
        enabled: false,
        child: Text(
          'Select category first',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: AppDimens.fontMd,
            color: AppColors.textHint,
          ),
        ),
      );
    }

    final skillsAsync = ref.watch(categorySkillsProvider(_pendingCategoryId));

    return skillsAsync.when(
      loading: () => const _LabeledFilterBox(
        label: 'Skill',
        child: Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Loading skills...',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: AppColors.textHint,
                ),
              ),
            ),
          ],
        ),
      ),
      error: (_, __) => const _LabeledFilterBox(
        label: 'Skill',
        enabled: false,
        child: Text(
          'No skills found',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: AppDimens.fontMd,
            color: AppColors.textHint,
          ),
        ),
      ),
      data: (List<SkillItem> skills) {
        if (skills.isEmpty) {
          return const _LabeledFilterBox(
            label: 'Skill',
            enabled: false,
            child: Text(
              'No skills available',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppDimens.fontMd,
                color: AppColors.textHint,
              ),
            ),
          );
        }

        final validSkill = skills.any((s) => s.value == _pendingSkillId)
            ? _pendingSkillId
            : null;

        return _WebSelectFilterBox<String>(
          label: 'Skill',
          hint: 'All Skills',
          selectedValue: validSkill,
          searchable: skills.length > 5,
          searchHint: 'Search skills...',
          options: [
            (value: '', label: 'All Skills'),
            ...skills.map((s) => (value: s.value, label: s.label)),
          ],
          onSelected: (val) => setState(() => _pendingSkillId = val),
          onCleared: () => setState(() => _pendingSkillId = ''),
        );
      },
    );
  }
}

/// Filter card container with web-friendly hover border & uniform sizing.
class _LabeledFilterBox extends StatefulWidget {
  final String label;
  final Widget child;
  final bool enabled;
  final bool isOpen;

  const _LabeledFilterBox({
    required this.label,
    required this.child,
    this.enabled = true,
    this.isOpen = false,
  });

  @override
  State<_LabeledFilterBox> createState() => _LabeledFilterBoxState();
}

class _LabeledFilterBoxState extends State<_LabeledFilterBox> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = !widget.enabled
        ? AppColors.cardBorder
        : widget.isOpen
        ? AppColors.primary
        : _hovered
        ? AppColors.primary.withValues(alpha: 0.45)
        : AppColors.cardBorder;

    return MouseRegion(
      onEnter: (_) {
        if (widget.enabled) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 74,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.md,
          vertical: AppDimens.xs,
        ),
        decoration: BoxDecoration(
          color: widget.enabled ? AppColors.surface : const Color(0xFFF9FAFB),
          border: Border.all(
            color: borderColor,
            width: widget.isOpen ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: AppDimens.fontXs,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            widget.child,
          ],
        ),
      ),
    );
  }
}

/// Web-friendly paginated + searchable Category dropdown inside a [_LabeledFilterBox].
class _WebCategoryFilterBox extends ConsumerStatefulWidget {
  final String selectedCategoryId;
  final String selectedCategoryLabel;
  final void Function(String id, String label) onSelected;
  final VoidCallback onCleared;

  const _WebCategoryFilterBox({
    required this.selectedCategoryId,
    required this.selectedCategoryLabel,
    required this.onSelected,
    required this.onCleared,
  });

  @override
  ConsumerState<_WebCategoryFilterBox> createState() =>
      _WebCategoryFilterBoxState();
}

class _WebCategoryFilterBoxState extends ConsumerState<_WebCategoryFilterBox> {
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _anchorKey = GlobalKey();
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  OverlayEntry? _overlayEntry;
  Timer? _debounce;
  bool _isOpen = false;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  String _query = '';
  int _requestToken = 0;
  List<CategoryItemModel> _items = [];
  String _resolvedLabel = '';

  @override
  void initState() {
    super.initState();
    _resolvedLabel = widget.selectedCategoryLabel;
    _scrollCtrl.addListener(_onScroll);
    Future.microtask(() => _fetch(query: '', reset: true));
  }

  @override
  void didUpdateWidget(covariant _WebCategoryFilterBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedCategoryId != oldWidget.selectedCategoryId ||
        widget.selectedCategoryLabel != oldWidget.selectedCategoryLabel) {
      _resolvedLabel = widget.selectedCategoryLabel;
      _syncLabelFromItems();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _syncLabelFromItems() {
    if (widget.selectedCategoryId.isEmpty) {
      _resolvedLabel = '';
      return;
    }
    for (final item in _items) {
      if (item.value == widget.selectedCategoryId) {
        _resolvedLabel = item.level;
        return;
      }
    }
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
            _scrollCtrl.position.maxScrollExtent - 48 &&
        !_isLoading &&
        !_isLoadingMore &&
        _hasMore) {
      _fetch(query: _query, reset: false);
    }
  }

  Future<void> _fetch({required String query, required bool reset}) async {
    final trimmed = query.trim();
    if (reset) {
      final token = ++_requestToken;
      if (mounted) {
        setState(() {
          _query = trimmed;
          _page = 1;
          _isLoading = true;
          _isLoadingMore = false;
          _hasMore = true;
        });
      }
      _overlayEntry?.markNeedsBuild();

      try {
        final res = await ref.read(
          searchableCategoryProvider((1, trimmed)).future,
        );
        if (!mounted || token != _requestToken) return;
        setState(() {
          _items = res.items;
          _isLoading = false;
          _hasMore = res.items.length >= AppConstants.defaultLimitSize;
          _syncLabelFromItems();
        });
        _overlayEntry?.markNeedsBuild();
      } catch (_) {
        if (!mounted || token != _requestToken) return;
        setState(() {
          _isLoading = false;
          _hasMore = false;
        });
        _overlayEntry?.markNeedsBuild();
      }
    } else {
      if (_isLoadingMore || !_hasMore) return;
      final token = _requestToken;
      final nextPage = _page + 1;
      setState(() => _isLoadingMore = true);
      _overlayEntry?.markNeedsBuild();

      try {
        final res = await ref.read(
          searchableCategoryProvider((nextPage, _query)).future,
        );
        if (!mounted || token != _requestToken) return;
        setState(() {
          _page = nextPage;
          _items = [..._items, ...res.items];
          _isLoadingMore = false;
          _hasMore = res.items.length >= AppConstants.defaultLimitSize;
          _syncLabelFromItems();
        });
        _overlayEntry?.markNeedsBuild();
      } catch (_) {
        if (!mounted || token != _requestToken) return;
        setState(() {
          _isLoadingMore = false;
          _hasMore = false;
        });
        _overlayEntry?.markNeedsBuild();
      }
    }
  }

  void _toggle() {
    if (_isOpen) {
      _close();
    } else {
      _open();
    }
  }

  void _open() {
    if (_overlayEntry != null) return;
    _overlayEntry = _buildOverlay();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
    if (_items.isEmpty && !_isLoading) {
      _fetch(query: _searchCtrl.text, reset: true);
    }
  }

  void _close() {
    _removeOverlay();
    if (mounted) setState(() => _isOpen = false);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _buildOverlay() {
    final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    final size = box?.size ?? const Size(240, 74);

    return OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _close,
            ),
          ),
          Positioned(
            width: size.width < 220 ? 240 : size.width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 6),
              child: Material(
                elevation: 8,
                shadowColor: Colors.black.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                color: Colors.white,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: SizedBox(
                          height: 36,
                          child: TextField(
                            controller: _searchCtrl,
                            autofocus: true,
                            onChanged: (val) {
                              _debounce?.cancel();
                              _debounce = Timer(
                                const Duration(milliseconds: 350),
                                () => _fetch(query: val, reset: true),
                              );
                            },
                            style: const TextStyle(fontSize: AppDimens.fontSm),
                            decoration: InputDecoration(
                              hintText: 'Search categories...',
                              hintStyle: const TextStyle(
                                fontSize: AppDimens.fontSm,
                                color: AppColors.textHint,
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                size: 16,
                                color: AppColors.textHint,
                              ),
                              suffixIcon: _searchCtrl.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 14),
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        _fetch(query: '', reset: true);
                                      },
                                    )
                                  : null,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(
                                  color: AppColors.cardBorder,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(
                                  color: AppColors.cardBorder,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.cardBorder),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 240),
                        child: _isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(20),
                                child: Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              )
                            : _items.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text(
                                  'No categories found',
                                  style: TextStyle(
                                    fontSize: AppDimens.fontSm,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                controller: _scrollCtrl,
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                itemCount:
                                    _items.length +
                                    1 +
                                    (_isLoadingMore ? 1 : 0),
                                separatorBuilder: (_, __) => const Divider(
                                  height: 1,
                                  color: Color(0xFFF3F4F6),
                                ),
                                itemBuilder: (context, index) {
                                  if (index == 0) {
                                    final isAll =
                                        widget.selectedCategoryId.isEmpty;
                                    return _WebMenuOptionTile(
                                      label: 'All Categories',
                                      isSelected: isAll,
                                      onTap: () {
                                        widget.onCleared();
                                        _close();
                                      },
                                    );
                                  }

                                  final itemIdx = index - 1;
                                  if (itemIdx >= _items.length) {
                                    return const Padding(
                                      padding: EdgeInsets.all(10),
                                      child: Center(
                                        child: SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      ),
                                    );
                                  }

                                  final item = _items[itemIdx];
                                  final isSelected =
                                      item.value == widget.selectedCategoryId;
                                  return _WebMenuOptionTile(
                                    label: item.level,
                                    isSelected: isSelected,
                                    onTap: () {
                                      setState(() => _resolvedLabel = item.level);
                                      widget.onSelected(item.value, item.level);
                                      _close();
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasSelection = widget.selectedCategoryId.isNotEmpty;
    final displayText = hasSelection
        ? (_resolvedLabel.isNotEmpty
              ? _resolvedLabel
              : widget.selectedCategoryId)
        : 'All Categories';

    return CompositedTransformTarget(
      link: _layerLink,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          key: _anchorKey,
          behavior: HitTestBehavior.opaque,
          onTap: _toggle,
          child: _LabeledFilterBox(
            label: 'Category',
            isOpen: _isOpen,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    displayText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppDimens.fontMd,
                      color: hasSelection
                          ? AppColors.textPrimary
                          : AppColors.textHint,
                    ),
                  ),
                ),
                if (hasSelection)
                  GestureDetector(
                    onTap: () {
                      _close();
                      widget.onCleared();
                    },
                    child: const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Icon(
                        Icons.close,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                AnimatedRotation(
                  turns: _isOpen ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 180),
                  child: const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary,
                    size: 18,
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

/// Web-friendly custom overlay dropdown for Skill & Price inside [_LabeledFilterBox].
class _WebSelectFilterBox<T> extends StatefulWidget {
  final String label;
  final String hint;
  final T? selectedValue;
  final List<({T value, String label})> options;
  final ValueChanged<T> onSelected;
  final VoidCallback? onCleared;
  final bool searchable;
  final String searchHint;

  const _WebSelectFilterBox({
    required this.label,
    required this.hint,
    required this.selectedValue,
    required this.options,
    required this.onSelected,
    this.onCleared,
    this.searchable = false,
    this.searchHint = 'Search...',
  });

  @override
  State<_WebSelectFilterBox<T>> createState() => _WebSelectFilterBoxState<T>();
}

class _WebSelectFilterBoxState<T> extends State<_WebSelectFilterBox<T>> {
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _anchorKey = GlobalKey();
  final TextEditingController _searchCtrl = TextEditingController();

  OverlayEntry? _overlayEntry;
  bool _isOpen = false;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _toggle() {
    if (_isOpen) {
      _close();
    } else {
      _open();
    }
  }

  void _open() {
    if (_overlayEntry != null) return;
    _searchCtrl.clear();
    _searchQuery = '';
    _overlayEntry = _buildOverlay();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _close() {
    _removeOverlay();
    if (mounted) setState(() => _isOpen = false);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _buildOverlay() {
    final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    final size = box?.size ?? const Size(220, 74);

    return OverlayEntry(
      builder: (context) {
        final q = _searchQuery.trim().toLowerCase();
        final filtered = q.isEmpty
            ? widget.options
            : widget.options
                  .where((o) => o.label.toLowerCase().contains(q))
                  .toList();

        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _close,
              ),
            ),
            Positioned(
              width: size.width < 200 ? 220 : size.width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: Offset(0, size.height + 6),
                child: Material(
                  elevation: 8,
                  shadowColor: Colors.black.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  color: Colors.white,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.searchable) ...[
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: SizedBox(
                              height: 36,
                              child: TextField(
                                controller: _searchCtrl,
                                autofocus: true,
                                onChanged: (val) {
                                  _searchQuery = val;
                                  _overlayEntry?.markNeedsBuild();
                                },
                                style: const TextStyle(
                                  fontSize: AppDimens.fontSm,
                                ),
                                decoration: InputDecoration(
                                  hintText: widget.searchHint,
                                  hintStyle: const TextStyle(
                                    fontSize: AppDimens.fontSm,
                                    color: AppColors.textHint,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    size: 16,
                                    color: AppColors.textHint,
                                  ),
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide: const BorderSide(
                                      color: AppColors.cardBorder,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide: const BorderSide(
                                      color: AppColors.cardBorder,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Divider(height: 1, color: AppColors.cardBorder),
                        ],
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 240),
                          child: filtered.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text(
                                    'No matching options',
                                    style: TextStyle(
                                      fontSize: AppDimens.fontSm,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, __) => const Divider(
                                    height: 1,
                                    color: Color(0xFFF3F4F6),
                                  ),
                                  itemBuilder: (context, index) {
                                    final opt = filtered[index];
                                    final isSelected =
                                        widget.selectedValue == opt.value ||
                                        (widget.selectedValue == null &&
                                            opt.value == '');
                                    return _WebMenuOptionTile(
                                      label: opt.label,
                                      isSelected: isSelected,
                                      onTap: () {
                                        widget.onSelected(opt.value);
                                        _close();
                                      },
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedOpt = widget.options.where(
      (o) => o.value == widget.selectedValue,
    );
    final hasSelection =
        widget.selectedValue != null &&
        widget.selectedValue != '' &&
        selectedOpt.isNotEmpty;
    final displayText = hasSelection ? selectedOpt.first.label : widget.hint;

    return CompositedTransformTarget(
      link: _layerLink,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          key: _anchorKey,
          behavior: HitTestBehavior.opaque,
          onTap: _toggle,
          child: _LabeledFilterBox(
            label: widget.label,
            isOpen: _isOpen,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    displayText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppDimens.fontMd,
                      color: hasSelection
                          ? AppColors.textPrimary
                          : AppColors.textHint,
                    ),
                  ),
                ),
                if (hasSelection && widget.onCleared != null)
                  GestureDetector(
                    onTap: () {
                      _close();
                      widget.onCleared!();
                    },
                    child: const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Icon(
                        Icons.close,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                AnimatedRotation(
                  turns: _isOpen ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 180),
                  child: const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary,
                    size: 18,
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

class _WebInlineSortDropdown extends StatelessWidget {
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _WebInlineSortDropdown({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.cardBorder),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          focusColor: Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: AppColors.textSecondary,
          ),
          style: const TextStyle(
            fontSize: AppDimens.fontMd,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          items: options
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _WebMenuOptionTile extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _WebMenuOptionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_WebMenuOptionTile> createState() => _WebMenuOptionTileState();
}

class _WebMenuOptionTileState extends State<_WebMenuOptionTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.isSelected
        ? AppColors.primaryLight
        : _hovered
        ? const Color(0xFFF8FAFC)
        : Colors.transparent;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          color: bg,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppDimens.fontMd,
                    fontWeight: widget.isSelected
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: widget.isSelected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              if (widget.isSelected) ...[
                const SizedBox(width: 8),
                const Icon(Icons.check, size: 16, color: AppColors.primary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
