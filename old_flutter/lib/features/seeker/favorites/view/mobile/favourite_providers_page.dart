import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/get_favourite_provider/get_favourite_provider_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/get_favourite_provider/get_favourite_provider_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/viewmodel/favorite_provider_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/viewmodel/get_favourite_provider_repository.dart';
import 'package:service_marketplace_au_frontend/features/seeker/home/view/mobile/widgets/favorite_icon.dart';
import 'package:service_marketplace_au_frontend/features/seeker/home/viewmodel/popular_providers_provider.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/pagination_loading.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/search_and_filter.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';

class FavouriteProvidersPage extends ConsumerStatefulWidget {
  const FavouriteProvidersPage({super.key});

  @override
  ConsumerState<FavouriteProvidersPage> createState() =>
      _FavouriteProvidersPageState();
}

class _FavouriteProvidersPageState
    extends ConsumerState<FavouriteProvidersPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Local state managed via ValueNotifiers instead of setState
  // Business logic follows the pattern of managing dynamic lists locally (handling appending for pagination)
  final _providersNotifier = ValueNotifier<List<ProviderItem>>([]);
  final _isLoadingNotifier = ValueNotifier<bool>(true);
  final _isPaginationLoadingNotifier = ValueNotifier<bool>(false);
  final _errorNotifier = ValueNotifier<String?>(null);
  final _hasMoreNotifier = ValueNotifier<bool>(true);

  // Design Pattern: Use ValueNotifiers for granular local UI state management (sort and filter)
  final _sortNotifier = ValueNotifier<String>('Most Popular');
  final _filterNotifier = ValueNotifier<Filter?>(null);

  int _currentPage = 1;
  static const int _limit = 12;

  static const _sortOptions = [
    'Most Popular',
    'Highest Rated',
    'Lowest Price',
    'Most Reviews',
  ];

  Future<void> _loadInitial() async {
    if (!mounted) return;
    _isLoadingNotifier.value = true;
    _errorNotifier.value = null;
    _currentPage = 1;
    _providersNotifier.value = [];
    _hasMoreNotifier.value = true;
    await _fetchData();
  }

  Future<void> _loadMore() async {
    if (!mounted) return;
    _isPaginationLoadingNotifier.value = true;
    await _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final (sortBy, order) = _parseSortOption(_sortNotifier.value);
      final filter = _filterNotifier.value;

      // Business Logic: use repository directly to handle pagination and appending to the list locally
      final request = GetFavouriteProviderRequest(
        page: _currentPage,
        limit: _limit,
        sortBy: sortBy,
        order: order,
        search: _searchController.text.trim().isNotEmpty
            ? _searchController.text.trim()
            : null,
        categoryID: filter?.category?.value,
        state: filter?.location,
        minRate: filter?.minPrice?.toString(),
        maxRate: filter?.maxPrice?.toString(),
      );

      final response = await ref
          .read(getFavouriteProviderRepositoryProvider)
          .getAllFavouriteProvider(request: request);

      if (mounted) {
        final newItems = response.data.items;
        if (_currentPage == 1) {
          _providersNotifier.value = newItems;
        } else {
          _providersNotifier.value = [..._providersNotifier.value, ...newItems];
        }
        _hasMoreNotifier.value = _currentPage < response.data.totalPages;
        _currentPage++;
        _isLoadingNotifier.value = false;
        _isPaginationLoadingNotifier.value = false;
      }
    } catch (e) {
      if (mounted) {
        _errorNotifier.value = e.toString();
        _isLoadingNotifier.value = false;
        _isPaginationLoadingNotifier.value = false;
      }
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

  void _onScroll() {
    // Design Pattern: Pagination by Scroll controller
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isPaginationLoadingNotifier.value &&
        _hasMoreNotifier.value &&
        !_isLoadingNotifier.value) {
      _loadMore();
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadInitial());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _providersNotifier.dispose();
    _isLoadingNotifier.dispose();
    _isPaginationLoadingNotifier.dispose();
    _errorNotifier.dispose();
    _hasMoreNotifier.dispose();
    _sortNotifier.dispose();
    _filterNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const SecondaryAppBar(title: "Favourite Providers"),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppDimens.md),
              child: Column(
                children: [
                  SearchAndFilter(
                    controller: _searchController,
                    hintText: "Search Providers",
                    onSearchSubmitted: (value) => _loadInitial(),
                    onApplyFilter: (filter) {
                      _filterNotifier.value = filter;
                      _loadInitial();
                    },
                    onClearFilter: () {
                      _searchController.text = "";
                      _loadInitial();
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
                        valueListenable: _sortNotifier,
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
                              items: _sortOptions
                                  .map(
                                    (String value) => DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(value),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (newValue) {
                                if (newValue != null) {
                                  _sortNotifier.value = newValue;
                                  _loadInitial();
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
              child: ValueListenableBuilder<bool>(
                valueListenable: _isLoadingNotifier,
                builder: (context, isLoading, _) {
                  return ValueListenableBuilder<List<ProviderItem>>(
                    valueListenable: _providersNotifier,
                    builder: (context, providers, _) {
                      if (isLoading && providers.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return ValueListenableBuilder<String?>(
                        valueListenable: _errorNotifier,
                        builder: (context, error, _) {
                          if (error != null && providers.isEmpty) {
                            return Center(child: Text(error));
                          }
                          if (providers.isEmpty) {
                            return const Center(
                              child: Text("No favourite providers found"),
                            );
                          }
                          return _buildProviderGrid(providers);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderGrid(List<ProviderItem> providers) {
    return RefreshIndicator(
      onRefresh: _loadInitial,
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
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
                childAspectRatio: 0.98,
              ),
              itemCount: providers.length,
              itemBuilder: (context, index) {
                return _ProviderCard(provider: providers[index]);
              },
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _isPaginationLoadingNotifier,
              builder: (context, isPaginationLoading, _) {
                if (isPaginationLoading) {
                  return const PaginationLoading(); // Separate Pagination Loading at bottom
                }
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(height: AppDimens.xl),
          ],
        ),
      ),
    );
  }
}

class _ProviderCard extends ConsumerStatefulWidget {
  final ProviderItem provider;
  const _ProviderCard({required this.provider});

  @override
  ConsumerState<_ProviderCard> createState() => _ProviderCardState();
}

class _ProviderCardState extends ConsumerState<_ProviderCard> {
  bool isBookmarked = false;
  @override
  void initState() {
    super.initState();

    isBookmarked = widget.provider.isFavourite;
  }

  @override
  Widget build(BuildContext context) {
    final watch = ref.watch(favoritesProvider);
    return GestureDetector(
      onTap: () {
        context.push(
          RouteNames.providerProfile.replaceAll(
            ':providerId',
            widget.provider.id,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.cardBorder),
        ),
        // Design Pattern: Profile card layout from AllProvidersPage, but favorite icon removed
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.sm),
          child: Stack(
            children: [
              Positioned(
                right: 10,
                top: 10,
                child: watch.maybeWhen(
                  loading: () => const SizedBox.shrink(),
                  orElse: () {
                    // Keeps icon visible even if provider state is AsyncError or AsyncData
                    return FavoriteIcon(
                      isBookmarked: isBookmarked,
                      onTap: () async {
                        final notifier = ref.read(favoritesProvider.notifier);
                        final previousState = isBookmarked;

                        // Optimistic UI update
                        setState(() => isBookmarked = !isBookmarked);

                        try {
                          if (previousState) {
                            await notifier.removeFavorite(widget.provider.id);
                          } else {
                            await notifier.addFavorite(widget.provider.id);
                          }

                          ref.invalidate(popularProvidersProvider);
                        } on DioException catch (e) {
                          // Revert UI state on failure
                          if (mounted) {
                            setState(() => isBookmarked = previousState);
                          }

                          if (!context.mounted) return;
                          final message =
                              e.response?.data?['message']?.toString() ??
                              "Failed to update favorite";

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(message),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        } catch (e) {
                          // Revert UI state on unexpected error
                          if (mounted) {
                            setState(() => isBookmarked = previousState);
                          }

                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("An error occurred: $e"),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Spacer(),
                  ProfilePic(
                    imageUrl: widget.provider.avatarUrl,
                    placeholder: widget.provider.name,
                    width: 70,
                    height: 70,
                    imageCircular: true,
                  ),
                  Spacer(),
                  Text(
                    widget.provider.name.isNotEmpty
                        ? widget.provider.name
                        : 'Provider',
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
                          widget.provider.categories.isNotEmpty
                              ? widget.provider.categories.first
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
                        widget.provider.avgRating?.toStringAsFixed(1) ?? "0",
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
                          (widget.provider.ratePerHourWeekday == null ||
                                  widget.provider.ratePerHourWeekday == 0)
                              ? "N/A"
                              : "\$${widget.provider.ratePerHourWeekday!.toStringAsFixed(0)} / hr",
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
                          widget.provider.state,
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
            ],
          ),
        ),
      ),
    );
  }
}
