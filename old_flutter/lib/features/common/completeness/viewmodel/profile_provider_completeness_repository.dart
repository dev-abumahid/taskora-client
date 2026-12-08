import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/model/get_provider_profile_completeness_response.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/model/get_provider_profile_completeness_response_data.dart';

final providerCompletenessRepositoryProvider =
    Provider<ProviderCompletenessRepository>(
      (ref) => ProviderCompletenessRepository(),
    );

class ProviderCompletenessRepository {
  Future<GetProviderProfileCompletenessResponseData?>
  getProfileCompleteness() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.profileCompleteness,
      );

      debugPrint('Get Profile Completeness Success: ${response.data}');

      // Target response.data envelope map, parse, and unpack the target core model
      return GetProviderProfileCompletenessResponse.fromJson(
        response.data as Map<String, dynamic>,
      ).data;
    } catch (e) {
      debugPrint('Repository Error (getProfileCompleteness): $e');
      rethrow;
    }
  }
}
