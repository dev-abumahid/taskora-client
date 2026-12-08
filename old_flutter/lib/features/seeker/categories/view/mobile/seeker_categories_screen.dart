import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/category_model.dart';
import 'package:service_marketplace_au_frontend/features/seeker/home/view/mobile/widgets/category_card.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/pagination_loading.dart';

class SeekerCategoriesScreen extends ConsumerStatefulWidget {
  const SeekerCategoriesScreen({super.key});

  @override
  ConsumerState<SeekerCategoriesScreen> createState() =>
      _SeekerCategoriesScreenState();
}

class _SeekerCategoriesScreenState
    extends ConsumerState<SeekerCategoriesScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final List<CategoryItemModel> _categories = [];

  Timer? _debounceTimer;
  int _page = 1;
  bool _hasMore = true;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  String _searchQuery = '';

  static const int _pageSize = 30;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      if (mounted) setState(() {});
    });
    _fetchCategories(page: 1);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll <= 250 &&
        !_isLoadingMore &&
        !_isLoading &&
        _hasMore) {
      _fetchCategories(page: _page + 1, isMore: true);
    }
  }

  void _onSearchChanged(String val) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() {
        _searchQuery = val.trim();
      });
      _fetchCategories(page: 1, search: _searchQuery);
    });
  }

  void _submitSearch(String val) {
    _debounceTimer?.cancel();
    setState(() {
      _searchQuery = val.trim();
    });
    _fetchCategories(page: 1, search: _searchQuery);
  }

  void _clearSearch() {
    _debounceTimer?.cancel();
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
    _fetchCategories(page: 1, search: '');
  }

  Future<void> _fetchCategories({
    required int page,
    bool isMore = false,
    String? search,
  }) async {
    final activeSearch = search ?? _searchQuery;

    if (isMore) {
      if (_isLoadingMore || !_hasMore) return;
      setState(() => _isLoadingMore = true);
    } else {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _hasMore = true;
      });
    }

    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': _pageSize,
        'sortBy': 'name',
        'order': 'ASC',
      };
      if (activeSearch.trim().isNotEmpty) {
        queryParams['search'] = activeSearch.trim();
      }

      final response = await ApiClient.instance.get(
        AppEndpoints.categories,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200 && response.data != null) {
        final categoryResponse =
            CategoryResponse.fromJson(response.data['data']);
        if (!mounted) return;

        setState(() {
          _page = page;
          if (isMore) {
            final existingIds = _categories.map((c) => c.id).toSet();
            final newItems = categoryResponse.items
                .where((c) => !existingIds.contains(c.id))
                .toList();
            _categories.addAll(newItems);
            _isLoadingMore = false;
            if (categoryResponse.items.length < _pageSize || newItems.isEmpty) {
              _hasMore = false;
            }
          } else {
            _categories.clear();
            _categories.addAll(categoryResponse.items);
            _isLoading = false;
            _hasMore = categoryResponse.items.length >= _pageSize;
          }
        });
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (isMore) {
          _isLoadingMore = false;
        } else {
          _isLoading = false;
          _errorMessage = e.toString();
        }
      });
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SecondaryAppBar(title: 'Categories'),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: _onSearchChanged,
                onSubmitted: _submitSearch,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Search categories...',
                  hintStyle: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF94A3B8),
                    size: 22,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Color(0xFF94A3B8),
                            size: 18,
                          ),
                          onPressed: _clearSearch,
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),

            // Content Area
            Expanded(
              child: Builder(
                builder: (context) {
                  if (_isLoading && _categories.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  }

                  if (_errorMessage != null && _categories.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Failed to load categories',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => _fetchCategories(page: 1),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (_categories.isEmpty) {
                    return Center(
                      child: Text(
                        _searchQuery.isNotEmpty
                            ? 'No categories match "$_searchQuery"'
                            : 'No categories available',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () => _fetchCategories(page: 1),
                    child: CustomScrollView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 1.15,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final cat = _categories[index];
                                return CategoryCard(
                                  category: cat,
                                  onTap: () {
                                    context.push(
                                      RouteNames.postTask,
                                      extra: cat,
                                    );
                                  },
                                );
                              },
                              childCount: _categories.length,
                            ),
                          ),
                        ),

                        // Bottom Loading indicator during scroll pagination
                        if (_isLoadingMore)
                          const SliverToBoxAdapter(
                            child: PaginationLoading(),
                          )
                        else if (!_hasMore && _categories.isNotEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text(
                                  'Showing all ${_categories.length} categories',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),

                        const SliverToBoxAdapter(
                          child: SizedBox(height: 24),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
