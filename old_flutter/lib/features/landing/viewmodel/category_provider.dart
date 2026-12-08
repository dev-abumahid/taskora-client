import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/category_model.dart';

// Fetches popular categories for home and landing carousels
final popularCategoriesProvider = FutureProvider.autoDispose<List<CategoryItemModel>>((
  ref,
) async {
  try {
    final response = await ApiClient.instance.get(
      AppEndpoints.categories,
      queryParameters: {
        'featured': true,
        'sortBy': 'name',
        'order': 'ASC',
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      final data = response.data['data'];
      List itemsList = [];
      if (data is List) {
        itemsList = data;
      } else if (data is Map && data['items'] is List) {
        itemsList = data['items'] as List;
      }
      if (itemsList.isNotEmpty) {
        return itemsList
            .map((e) => CategoryItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    }
  } catch (e) {
    debugPrint('Error fetching popular categories with featured=true: $e');
  }

  // Fallback: fetch first page in case featured is not supported
  try {
    final response = await ApiClient.instance.get(
      AppEndpoints.categories,
      queryParameters: {
        'page': 1,
        'limit': AppConstants.defaultLimitSize,
        'sortBy': 'name',
        'order': 'ASC',
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      final data = response.data['data'];
      List itemsList = [];
      if (data is List) {
        itemsList = data;
      } else if (data is Map && data['items'] is List) {
        itemsList = data['items'] as List;
      }
      return itemsList
          .map((e) => CategoryItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  } catch (e) {
    debugPrint('Error fetching popular categories fallback: $e');
    return [];
  }
});

// Fetches first page of categories (paginated limit) — prefer categoryPageProvider/searchableCategoryProvider for full lists.
final categoryProvider = FutureProvider.autoDispose<CategoryResponse>((
  ref,
) async {
  try {
    final response = await ApiClient.instance.get(
      AppEndpoints.categories,
      queryParameters: {
        'page': 1,
        'limit': AppConstants.defaultLimitSize,
        'sortBy': 'name',
        'order': 'ASC',
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      return CategoryResponse.fromJson(response.data['data']);
    } else {
      throw Exception('Failed to load categories');
    }
  } on DioException catch (_) {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.categories,
        queryParameters: {'sortBy': 'name', 'order': 'ASC'},
      );
      if (response.statusCode == 200 && response.data != null) {
        return CategoryResponse.fromJson(response.data['data']);
      }
    } catch (_) {}
    throw Exception('Failed to load categories');
  }
});

// Fetches categories page-by-page (defaultLimitSize = 30).
final categoryPageProvider = FutureProvider.autoDispose
    .family<CategoryResponse, int>((ref, page) async {
      try {
        final response = await ApiClient.instance.get(
          AppEndpoints.categories,
          queryParameters: {
            'page': page,
            'limit': AppConstants.defaultLimitSize,
            'sortBy': 'name',
            'order': 'ASC',
          },
        );

        if (response.statusCode == 200 && response.data != null) {
          return CategoryResponse.fromJson(response.data['data']);
        } else {
          throw Exception('Failed to load categories');
        }
      } on DioException catch (_) {
        try {
          final response = await ApiClient.instance.get(
            AppEndpoints.categories,
            queryParameters: {'sortBy': 'name', 'order': 'ASC'},
          );
          if (response.statusCode == 200 && response.data != null) {
            return CategoryResponse.fromJson(response.data['data']);
          }
        } catch (_) {}
        throw Exception('Failed to load categories');
      }
    });

// Fetches featured categories (with graceful fallback if 'featured' returns empty)
final featuredCategoryProvider = FutureProvider.autoDispose<CategoryResponse>((
  ref,
) async {
  try {
    final response = await ApiClient.instance.get(
      AppEndpoints.categories,
      queryParameters: {
        'featured': true,
        'sortBy': 'name',
        'order': 'ASC',
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      final res = CategoryResponse.fromJson(response.data['data']);
      if (res.items.isNotEmpty) {
        return res;
      }
    }
  } catch (_) {}

  // Fallback: fetch without featured filter
  try {
    final fallbackResponse = await ApiClient.instance.get(
      AppEndpoints.categories,
      queryParameters: {
        'page': 1,
        'limit': 15,
        'sortBy': 'name',
        'order': 'ASC',
      },
    );
    if (fallbackResponse.statusCode == 200 &&
        fallbackResponse.data != null) {
      return CategoryResponse.fromJson(fallbackResponse.data['data']);
    }
  } catch (e) {
    debugPrint('Error fetching featured categories fallback: $e');
  }

  return CategoryResponse(
    items: [],
    total: 0,
    page: 1,
    limit: 15,
    totalPages: 0,
  );
});

final searchableCategoryProvider = FutureProvider.autoDispose
    .family<CategoryResponse, (int page, String query)>((ref, arg) async {
      final (page, query) = arg; // Destructure the record

      try {
        final response = await ApiClient.instance.get(
          AppEndpoints.categories,
          queryParameters: {
            'page': page,
            'limit': AppConstants.defaultLimitSize,
            'sortBy': 'name',
            'order': 'ASC',
            if (query.trim().isNotEmpty) 'search': query.trim(),
          },
        );

        if (response.statusCode == 200 && response.data != null) {
          return CategoryResponse.fromJson(response.data['data']);
        } else {
          throw Exception('Failed to load categories');
        }
      } on DioException catch (_) {
        try {
          final response = await ApiClient.instance.get(
            AppEndpoints.categories,
            queryParameters: {'sortBy': 'name', 'order': 'ASC'},
          );
          if (response.statusCode == 200 && response.data != null) {
            return CategoryResponse.fromJson(response.data['data']);
          }
        } catch (_) {}
        throw Exception('Failed to load categories');
      }
    });
