import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/admin/categories/data/admin_category_api_service.dart';
import 'package:service_marketplace_au_frontend/features/admin/categories/model/admin_category_model.dart';

class AdminCategoriesState {
  final bool isLoading;
  final String? error;
  final List<AdminCategoryItem> categories;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final bool hasMore;
  final bool hasExactTotal;
  final String searchQuery;
  final String? sortBy;
  final String? order;

  const AdminCategoriesState({
    this.isLoading = false,
    this.error,
    this.categories = const [],
    this.total = 0,
    this.page = 1,
    this.limit = 10,
    this.totalPages = 1,
    this.hasMore = false,
    this.hasExactTotal = false,
    this.searchQuery = '',
    this.sortBy = 'name',
    this.order = 'ASC',
  });

  AdminCategoriesState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    List<AdminCategoryItem>? categories,
    int? total,
    int? page,
    int? limit,
    int? totalPages,
    bool? hasMore,
    bool? hasExactTotal,
    String? searchQuery,
    String? sortBy,
    String? order,
  }) {
    return AdminCategoriesState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      categories: categories ?? this.categories,
      total: total ?? this.total,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      totalPages: totalPages ?? this.totalPages,
      hasMore: hasMore ?? this.hasMore,
      hasExactTotal: hasExactTotal ?? this.hasExactTotal,
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
      order: order ?? this.order,
    );
  }
}

final adminCategoriesViewModelProvider =
    NotifierProvider<AdminCategoriesViewModel, AdminCategoriesState>(
  AdminCategoriesViewModel.new,
);

class AdminCategoriesViewModel extends Notifier<AdminCategoriesState> {
  @override
  AdminCategoriesState build() {
    Future.microtask(() => loadCategories());
    return const AdminCategoriesState(isLoading: true);
  }

  AdminCategoryApiService get _api => ref.read(adminCategoryApiServiceProvider);

  Future<void> loadCategories({
    int? page,
    int? limit,
    String? search,
  }) async {
    final targetPage = page ?? state.page;
    final targetLimit = limit ?? state.limit;
    final targetSearch = search ?? state.searchQuery;

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      searchQuery: targetSearch,
    );

    try {
      final res = await _api.getCategories(
        page: targetPage,
        limit: targetLimit,
        search: targetSearch.isNotEmpty ? targetSearch : null,
        sortBy: state.sortBy,
        order: state.order,
      );

      // If advancing to the next page yields no items (e.g. exact multiple of limit),
      // keep the user on the previous non-empty page and disable "Next".
      if (targetPage > state.page && res.items.isEmpty && state.categories.isNotEmpty) {
        state = state.copyWith(
          isLoading: false,
          hasMore: false,
          totalPages: state.page,
        );
        return;
      }

      // If reloading the current page > 1 yields no items (e.g. last item deleted), step back.
      if (targetPage > 1 && res.items.isEmpty) {
        await loadCategories(
          page: targetPage - 1,
          limit: targetLimit,
          search: targetSearch,
        );
        return;
      }

      state = state.copyWith(
        isLoading: false,
        categories: res.items,
        total: res.total,
        page: res.page,
        limit: targetLimit,
        totalPages: res.totalPages,
        hasMore: res.hasMore,
        hasExactTotal: res.hasExactTotal,
      );
    } catch (e) {
      debugPrint('AdminCategoriesViewModel error (loadCategories): $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  void setSearch(String query) {
    if (query == state.searchQuery) return;
    loadCategories(page: 1, search: query);
  }

  void setPage(int newPage) {
    if (state.isLoading || newPage < 1 || newPage == state.page) return;
    if (newPage > state.page && !state.hasMore && newPage > state.totalPages) {
      return;
    }
    loadCategories(page: newPage);
  }

  void setLimit(int newLimit) {
    if (newLimit == state.limit) return;
    loadCategories(page: 1, limit: newLimit);
  }

  Future<void> refresh() async {
    await loadCategories(page: state.page);
  }

  Future<AdminCategoryItem?> getCategoryDetails(String id) async {
    try {
      return await _api.getCategoryById(id);
    } catch (e) {
      debugPrint('AdminCategoriesViewModel error (getCategoryDetails): $e');
      rethrow;
    }
  }

  Future<void> createCategory(AdminCategoryRequest req) async {
    try {
      await _api.createCategory(req);
      await loadCategories();
    } catch (e) {
      debugPrint('AdminCategoriesViewModel error (createCategory): $e');
      rethrow;
    }
  }

  Future<void> updateCategory(String id, AdminCategoryRequest req) async {
    try {
      await _api.updateCategory(id, req);
      await loadCategories();
    } catch (e) {
      debugPrint('AdminCategoriesViewModel error (updateCategory): $e');
      rethrow;
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _api.deleteCategory(id);
      await loadCategories();
    } catch (e) {
      debugPrint('AdminCategoriesViewModel error (deleteCategory): $e');
      rethrow;
    }
  }

  Future<List<AdminCategorySkill>> getCategorySkills(String categoryId) async {
    try {
      return await _api.getCategorySkills(categoryId);
    } catch (e) {
      debugPrint('AdminCategoriesViewModel error (getCategorySkills): $e');
      rethrow;
    }
  }

  Future<List<AdminCategorySkill>> addCategorySkills(
    String categoryId,
    List<String> skills,
  ) async {
    try {
      return await _api.addCategorySkills(categoryId, skills);
    } catch (e) {
      debugPrint('AdminCategoriesViewModel error (addCategorySkills): $e');
      rethrow;
    }
  }

  Future<AdminCategorySkill> updateCategorySkill(
    String skillId,
    String name,
  ) async {
    try {
      return await _api.updateCategorySkill(skillId, name);
    } catch (e) {
      debugPrint('AdminCategoriesViewModel error (updateCategorySkill): $e');
      rethrow;
    }
  }

  Future<void> deleteCategorySkill(String skillId) async {
    try {
      await _api.deleteCategorySkill(skillId);
    } catch (e) {
      debugPrint('AdminCategoriesViewModel error (deleteCategorySkill): $e');
      rethrow;
    }
  }
}
