import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/common/category/model/providers_browse_response.dart';

final providersBrowseProvider =
    FutureProvider.autoDispose.family<ProvidersBrowseResponse, String>((
      ref,
      categoryId,
    ) async {
      try {
        final response = await ApiClient.instance.get(
          AppEndpoints.providersBrowse,
          queryParameters: {'categoryId': categoryId},
        );
        return ProvidersBrowseResponse.fromJson(
          response.data as Map<String, dynamic>,
        );
      } on DioException catch (e) {
        throw Exception(e.message ?? 'Failed to load providers');
      }
    });
