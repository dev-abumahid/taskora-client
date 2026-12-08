import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/category_model.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/landing_category_card.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/section_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

class CategoryListPage extends ConsumerStatefulWidget {
  const CategoryListPage({super.key});

  @override
  ConsumerState<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends ConsumerState<CategoryListPage> {
  final ScrollController _scrollController = ScrollController();
  final List<CategoryItemModel> _categories = [];
  int _page = 1;
  bool _hasMore = true;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;

  static const int _pageSize = 30;

  @override
  void initState() {
    super.initState();
    _fetchCategories(page: 1);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 350 &&
        !_isLoadingMore &&
        !_isLoading &&
        _hasMore) {
      _fetchCategories(page: _page + 1, isMore: true);
    }
  }

  Future<void> _fetchCategories({required int page, bool isMore = false}) async {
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
      final response = await ApiClient.instance.get(
        AppEndpoints.categories,
        queryParameters: {
          'page': page,
          'limit': _pageSize,
          'sortBy': 'name',
          'order': 'ASC',
        },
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
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref
        .watch(authViewmodelProvider)
        .maybeWhen(data: (s) => s, orElse: () => null);
    final isLoggedIn = authState?.isAuthenticated ?? false;
    final isProvider = authState?.authResponse?.user.role == 'provider';
    final navRole = isProvider ? NavBarRole.provider : NavBarRole.seeker;
    final homeRoute = !isLoggedIn
        ? RouteNames.landing
        : isProvider
            ? RouteNames.providerHome
            : RouteNames.seekerHome;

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
          if (isLoggedIn)
            Builder(
              builder: (scaffoldContext) {
                return LoggedInNavBar(
                  role: navRole,
                  onMenuPressed: () {
                    Scaffold.of(scaffoldContext).openDrawer();
                  },
                );
              },
            )
          else
            const WebNavBar(),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (ScrollNotification scrollInfo) {
                if (scrollInfo.metrics.pixels >=
                        scrollInfo.metrics.maxScrollExtent - 350 &&
                    !_isLoadingMore &&
                    !_isLoading &&
                    _hasMore) {
                  _fetchCategories(page: _page + 1, isMore: true);
                }
                return false;
              },
              child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title area
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobileOrTablet
                          ? AppDimens.md
                          : AppDimens.pageHPadding,
                      vertical:
                          isMobileOrTablet ? AppDimens.lg : AppDimens.xl2,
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
                            title: 'Categories',
                            highlightedWord: '',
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

                  // Data Display
                  if (_isLoading && _categories.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(AppDimens.xl3),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_errorMessage != null && _categories.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(AppDimens.xl2),
                      child: Center(
                        child: Column(
                          children: [
                            const Text(
                              'Failed to load categories',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: AppDimens.fontMd,
                              ),
                            ),
                            const SizedBox(height: AppDimens.md),
                            ElevatedButton(
                              onPressed: () => _fetchCategories(page: 1),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (_categories.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(AppDimens.xl3),
                      child: Center(
                        child: Text(
                          'No categories available',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: AppDimens.fontMd,
                          ),
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobileOrTablet
                            ? AppDimens.md
                            : AppDimens.pageHPadding,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppDimens.landingMaxWidth,
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final cols = isMobileOrTablet ? 2 : 5;
                              final itemWidth = (constraints.maxWidth -
                                      AppDimens.md * (cols - 1)) /
                                  cols;
                              return Wrap(
                                spacing: AppDimens.md,
                                runSpacing: AppDimens.md,
                                children: _categories.map((cat) {
                                  return SizedBox(
                                    width: itemWidth,
                                    height: 165,
                                    child: LandingCategoryCard(
                                      id: cat.id,
                                      name: cat.name,
                                      bannerUrl: cat.bannerUrl,
                                      iconUrl: cat.iconUrl,
                                      onTap: () {
                                        context.push(
                                          RouteNames.categoryDetails
                                              .replaceFirst(
                                            ':categoryId',
                                            cat.id,
                                          ),
                                          extra: {
                                            'categoryName': cat.name,
                                          },
                                        );
                                      },
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),
                        ),
                      ),
                    ),

                  // Bottom loading / pagination controls
                  if (_isLoadingMore)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppDimens.xl),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_hasMore && _categories.isNotEmpty)
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppDimens.xl),
                      child: Center(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _fetchCategories(page: _page + 1, isMore: true),
                          icon: const Icon(Icons.expand_more,
                              color: AppColors.primary),
                          label: const Text(
                            'Load More Categories',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    )
                  else if (!_hasMore && _categories.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimens.xl,
                      ),
                      child: Center(
                        child: Text(
                          'Showing all ${_categories.length} categories',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: AppDimens.fontSm,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: AppDimens.sectionSpacing),
                  const WebFooter(),
                ],
              ),
            ),
            ),
          ),
        ],
      ),
    );
  }
}
