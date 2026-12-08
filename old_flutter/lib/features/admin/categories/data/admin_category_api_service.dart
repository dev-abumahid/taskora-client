import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/admin/categories/model/admin_category_model.dart';

final adminCategoryApiServiceProvider =
    Provider<AdminCategoryApiService>((ref) {
  return AdminCategoryApiService();
});

class AdminCategoryApiService {
  Future<AdminCategoryListResponse> getCategories({
    int page = 1,
    int limit = 10,
    String? sortBy,
    String? order,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
        'sortBy': (sortBy != null && sortBy.trim().isNotEmpty)
            ? sortBy.trim()
            : 'name',
        'order': (order != null && order != '--' && order.trim().isNotEmpty)
            ? order.trim()
            : 'ASC',
      };
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }

      final response = await ApiClient.instance.get(
        AppEndpoints.categories,
        queryParameters: queryParams,
      );

      final responseData = response.data as Map<String, dynamic>;
      final rawData = responseData['data'];
      return AdminCategoryListResponse.fromResponse(
        rawData,
        page: page,
        limit: limit,
      );
    } catch (e) {
      debugPrint('AdminCategoryApiService Error (getCategories): $e');
      rethrow;
    }
  }

  Future<AdminCategoryItem> getCategoryById(String id) async {
    try {
      final endpoint = '${AppEndpoints.categories}/$id';
      final response = await ApiClient.instance.get(endpoint);
      final responseData = response.data as Map<String, dynamic>;
      final data = responseData['data'] as Map<String, dynamic>;
      return AdminCategoryItem.fromJson(data);
    } catch (e) {
      debugPrint('AdminCategoryApiService Error (getCategoryById $id): $e');
      rethrow;
    }
  }

  Future<AdminCategoryItem> createCategory(AdminCategoryRequest request) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.categories,
        data: request.toCreateJson(),
      );
      final responseData = response.data as Map<String, dynamic>;
      final data =
          (responseData['data'] ?? responseData) as Map<String, dynamic>;
      return AdminCategoryItem.fromJson(data);
    } catch (e) {
      debugPrint('AdminCategoryApiService Error (createCategory): $e');
      rethrow;
    }
  }

  Future<AdminCategoryItem> updateCategory(
    String id,
    AdminCategoryRequest request, {
    bool isPatch = false,
  }) async {
    try {
      final endpoint = '${AppEndpoints.categories}/$id';
      final response = isPatch
          ? await ApiClient.instance.patch(endpoint, data: request.toUpdateJson())
          : await ApiClient.instance.put(endpoint, data: request.toUpdateJson());
      final responseData = response.data as Map<String, dynamic>;
      final data =
          (responseData['data'] ?? responseData) as Map<String, dynamic>;
      return AdminCategoryItem.fromJson(data);
    } catch (e) {
      debugPrint('AdminCategoryApiService Error (updateCategory $id): $e');
      rethrow;
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      final endpoint = '${AppEndpoints.categories}/$id';
      await ApiClient.instance.delete(endpoint);
    } catch (e) {
      debugPrint('AdminCategoryApiService Error (deleteCategory $id): $e');
      rethrow;
    }
  }

  Future<List<AdminCategorySkill>> getCategorySkills(String categoryId) async {
    try {
      final endpoint = AppEndpoints.categoryAllSkills.replaceAll(
        '{categoryId}',
        categoryId,
      );
      final response = await ApiClient.instance.get(endpoint);
      final responseData = response.data as Map<String, dynamic>;
      final raw = responseData['data'];
      if (raw is List) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(AdminCategorySkill.fromJson)
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint(
        'AdminCategoryApiService Error (getCategorySkills $categoryId): $e',
      );
      rethrow;
    }
  }

  /// Calls `POST /api/categories/add-skill/:categoryId` with a raw JSON array of strings.
  Future<List<AdminCategorySkill>> addCategorySkills(
    String categoryId,
    List<String> skills,
  ) async {
    try {
      final cleanSkills = skills
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (cleanSkills.isEmpty) return [];

      final endpoint = AppEndpoints.categoryAddSkill.replaceAll(
        '{categoryId}',
        categoryId,
      );
      final response = await ApiClient.instance.post(
        endpoint,
        data: cleanSkills,
      );
      final responseData = response.data as Map<String, dynamic>;
      final raw = responseData['data'];
      if (raw is List) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(AdminCategorySkill.fromJson)
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint(
        'AdminCategoryApiService Error (addCategorySkills $categoryId): $e',
      );
      rethrow;
    }
  }

  /// Calls `PUT /api/categories/update-skill/:skillId` with `{"name": name}`.
  Future<AdminCategorySkill> updateCategorySkill(
    String skillId,
    String name,
  ) async {
    try {
      final endpoint = AppEndpoints.categoryUpdateSkill.replaceAll(
        '{skillId}',
        skillId,
      );
      final response = await ApiClient.instance.put(
        endpoint,
        data: {'name': name.trim()},
      );
      final responseData = response.data as Map<String, dynamic>;
      final data =
          (responseData['data'] ?? responseData) as Map<String, dynamic>;
      return AdminCategorySkill.fromJson(data);
    } catch (e) {
      debugPrint(
        'AdminCategoryApiService Error (updateCategorySkill $skillId): $e',
      );
      rethrow;
    }
  }

  /// Calls `DELETE /api/categories/delete-skill/:skillId`.
  Future<void> deleteCategorySkill(String skillId) async {
    try {
      final endpoint = AppEndpoints.categoryDeleteSkill.replaceAll(
        '{skillId}',
        skillId,
      );
      await ApiClient.instance.delete(endpoint);
    } catch (e) {
      debugPrint(
        'AdminCategoryApiService Error (deleteCategorySkill $skillId): $e',
      );
      rethrow;
    }
  }
}
