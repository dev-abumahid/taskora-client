import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/seeker/browse_providers/viewmodel/browse_providers_provider.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/viewmodel/favorite_provider_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/home/model/provider_model.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/pagination_loading.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/search_and_filter.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';

class AllProvidersPage extends ConsumerStatefulWidget {
  final String? query;

  const AllProvidersPage({super.key, this.query});

  @override
  ConsumerState<AllProvidersPage> createState() => _AllProvidersPageState();
}

class _AllProvidersPageState extends ConsumerState<AllProvidersPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Use ValueNotifiers to maintain local state and avoid full page rebuilds
  final _currentSort = ValueNotifier<String>('Most Popular');
  Filter? _currentFilter;

  static const _sortOptions = [
    'Most Popular',
    'Highest Rated',
    'Lowest Price',
    'Most Reviews',
  ];

  void _loadProviders({Filter? filter}) {
    if (filter != null) {
      _currentFilter = filter;
    }
    final activeFilter = filter ?? _currentFilter;
    final (sortBy, order) = _parseSortOption(_currentSort.value);

    ref
        .read(browseProvidersProvider.notifier)
        .search(
          categoryId: activeFilter?.category?.value ?? '',
          skillId: activeFilter?.skill?.value ?? '',
          stateFilter: activeFilter?.location ?? _searchController.text,
          minRate: activeFilter?.minPrice,
          maxRate: activeFilter?.maxPrice,
          sortBy: sortBy,
          order: order,
        );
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

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.query ?? '';
    final filter = Filter(location: widget.query);

    Future.microtask(() => _loadProviders(filter: filter));
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(browseProvidersProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final browseState = ref.watch(browseProvidersProvider);
    final providers = browseState.providers;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const SecondaryAppBar(title: "Providers"),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppDimens.md),
              child: Column(
                children: [
                  SearchAndFilter(
                    controller: _searchController,
                    hintText: "Search Location",
                    showSkillFilter: true,
                    initialFilter: _currentFilter,
                    onSearchSubmitted: (value) {
                      setState(() => _currentFilter = null);
                      _loadProviders();
                    },
                    onApplyFilter: (filter) {
                      setState(() => _currentFilter = filter);
                      _loadProviders(filter: filter);
                    },
                    onClearFilter: () {
                      _searchController.text = "";
                      setState(() => _currentFilter = null);
                      _loadProviders();
                    },
                  ),
                  const SizedBox(height: AppDimens.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text(
                        "Sort:",
                        style: TextStyle(
                          fontSize: AppDimens.fontMd,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: AppDimens.xs),
                      ValueListenableBuilder<String>(
                        valueListenable: _currentSort,
                        builder: (context, currentSort, _) {
                          return DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: currentSort,
                              focusColor: Colors.transparent,
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                size: 20,
                              ),
                              style: const TextStyle(
                                fontSize: AppDimens.fontMd,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                              items: _sortOptions.map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                if (newValue != null) {
                                  _currentSort.value = newValue;
                                  _loadProviders();
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: browseState.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    ) // Initial/Search loading
                  : browseState.error != null && providers.isEmpty
                  ? Center(child: Text(browseState.error!))
                  : providers.isEmpty
                  ? const Center(child: Text("No providers found"))
                  : _buildProviderGrid(
                      providers,
                      browseState.hasMore,
                      browseState.isPaginationLoading, // Pagination loading
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderGrid(
    List<ProviderModel> providers,
    bool hasMore,
    bool isPaginationLoading,
  ) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppDimens.md,
              mainAxisSpacing: AppDimens.md,
              childAspectRatio: 0.68,
            ),
            itemCount: providers.length,
            itemBuilder: (context, index) {
              final provider = providers[index];
              return _ProviderProfileCard(provider: provider);
            },
          ),
          if (isPaginationLoading) const PaginationLoading(),
          const SizedBox(height: AppDimens.xl),
        ],
      ),
    );
  }
}

class _ProviderProfileCard extends ConsumerWidget {
  final ProviderModel provider;

  const _ProviderProfileCard({required this.provider});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        final inSeekerShell = GoRouterState.of(
          context,
        ).uri.path.startsWith(RouteNames.seekerHome);
        final route = inSeekerShell
            ? '${RouteNames.seekerHome}/provider/${provider.id}'
            : RouteNames.providerProfile.replaceAll(':providerId', provider.id);
        context.push(route);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () async {
                  final isFavourite = provider.isFavourite;
                  // Optimistic UI update in the browse list
                  ref
                      .read(browseProvidersProvider.notifier)
                      .toggleFavoriteLocally(provider.id, !isFavourite);

                  try {
                    if (isFavourite) {
                      await ref
                          .read(favoritesProvider.notifier)
                          .removeFavorite(provider.id);
                    } else {
                      await ref
                          .read(favoritesProvider.notifier)
                          .addFavorite(provider.id);
                    }
                  } catch (e) {
                    // Revert UI update on failure
                    ref
                        .read(browseProvidersProvider.notifier)
                        .toggleFavoriteLocally(provider.id, isFavourite);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Failed to update favorite"),
                        ),
                      );
                    }
                  }
                },
                child: Icon(
                  provider.isFavourite
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimens.sm),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ProfilePic(
                    imageUrl: provider.avatarUrl ?? "",
                    placeholder: provider.name,
                    width: 70,
                    height: 70,
                    imageCircular: true,
                  ),
                  const SizedBox(height: AppDimens.sm),
                  Text(
                    provider.name.isNotEmpty ? provider.name : 'Provider',
                    style: const TextStyle(
                      fontSize: AppDimens.fontMd,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          provider.categories.isNotEmpty
                              ? provider.categories.first
                              : 'Category',
                          style: const TextStyle(
                            fontSize: AppDimens.fontSm,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      Text(
                        provider.avgRating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: AppDimens.fontSm,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          (provider.ratePerHourWeekday == null ||
                                  provider.ratePerHourWeekday == 0)
                              ? "N/A"
                              : '\$${provider.ratePerHourWeekday!.toStringAsFixed(0)} / hr',
                          style: const TextStyle(
                            fontSize: AppDimens.fontSm,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      Flexible(
                        child: Text(
                          provider.state ?? 'Victoria',
                          style: const TextStyle(
                            fontSize: AppDimens.fontSm,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
