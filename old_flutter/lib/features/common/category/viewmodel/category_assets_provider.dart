import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/common/category/model/category_assets_response.dart';
import 'package:service_marketplace_au_frontend/features/common/category/model/category_detail_model.dart';

/// Fetches full category details from GET /api/categories/{id}
final categoryDetailsProvider =
    FutureProvider.autoDispose.family<CategoryDetailModel, String>((ref, id) async {
  final cleanId = id.trim();
  if (cleanId.isEmpty) {
    throw Exception('Category ID cannot be empty');
  }
  try {
    final response = await ApiClient.instance.get(
      AppEndpoints.categoryById.replaceAll('{id}', cleanId),
    );
    if (response.data is Map<String, dynamic>) {
      return CategoryDetailModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } else {
      throw Exception('Unexpected response format');
    }
  } on DioException catch (e) {
    throw Exception(e.message ?? 'Failed to load category details');
  }
});

/// Backwards compatibility provider for assets
final categoryAssetsProvider =
    FutureProvider.autoDispose.family<CategoryAssetsResponse, String>((ref, id) async {
  final cleanId = id.trim();
  if (cleanId.isEmpty) {
    throw Exception('Category ID cannot be empty');
  }
  try {
    final response = await ApiClient.instance.get(
      AppEndpoints.categoryById.replaceAll('{id}', cleanId),
    );
    return CategoryAssetsResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  } on DioException catch (e) {
    throw Exception(e.message ?? 'Failed to load category assets');
  }
});
