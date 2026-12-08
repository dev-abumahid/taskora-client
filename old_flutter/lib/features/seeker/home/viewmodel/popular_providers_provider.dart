import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/seeker/home/model/provider_model.dart';
import 'package:dio/dio.dart';

final popularProvidersProvider =
    FutureProvider.autoDispose<List<ProviderModel>>((ref) async {
      try {
        final response = await ApiClient.instance.get(AppEndpoints.providers);

        if (response.statusCode == 200) {
          final data = response.data;
          // Handle both a bare list and a wrapped { success, data } response
          List<dynamic> raw;
          if (data is List) {
            raw = data;
          } else if (data is Map &&
              data['data'] is Map &&
              data['data']['items'] is List) {
            raw = data['data']['items'] as List<dynamic>;
          } else if (data is Map && data['data'] is List) {
            raw = data['data'] as List<dynamic>;
          } else {
            raw = [];
          }

          return raw
              .map((e) => ProviderModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else {
          throw Exception('Failed to load providers');
        }
      } on DioException catch (e) {
        // 401 = not authenticated yet — return empty list so the home page
        // renders without an error (providers are optional on the home screen).
        if (e.response?.statusCode == 401) return [];
        throw Exception(e.message ?? 'Failed to load providers');
      }
    });
