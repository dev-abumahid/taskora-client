import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/skill_item.dart';

/// Fetches all skills belonging to a specific [categoryId] via
/// `GET /api/categories/all-skills/:categoryId` (sorted alphabetically by name ASC).
final categorySkillsProvider = FutureProvider.autoDispose
    .family<List<SkillItem>, String>((ref, categoryId) async {
      final cleanId = categoryId.trim();
      if (cleanId.isEmpty) return [];

      try {
        final endpoint = AppEndpoints.categoryAllSkills.replaceAll(
          '{categoryId}',
          cleanId,
        );
        final response = await ApiClient.instance.get(endpoint);

        if (response.statusCode == 200 && response.data != null) {
          final raw = response.data;
          final dynamic data = raw is Map<String, dynamic>
              ? (raw['data'] ?? raw['items'] ?? [])
              : raw;
          if (data is List) {
            return data
                .whereType<Map<String, dynamic>>()
                .map(SkillItem.fromJson)
                .toList();
          }
          if (data is Map<String, dynamic> && data['items'] is List) {
            return (data['items'] as List)
                .whereType<Map<String, dynamic>>()
                .map(SkillItem.fromJson)
                .toList();
          }
          return [];
        }
        throw Exception('Failed to load skills');
      } on DioException catch (e) {
        final msg = e.response?.data is Map<String, dynamic>
            ? e.response?.data['message']?.toString()
            : null;
        throw Exception(msg ?? e.message ?? 'Failed to load skills');
      }
    });
