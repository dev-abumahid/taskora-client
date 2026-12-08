import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_providers_list/get_providers_list_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_providers_list/get_providers_list_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_providers_detail/get_providers_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_providers_detail/get_providers_detail_response.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_deactivate_user/patch_deactivate_user_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_deactivate_user/patch_deactivate_user_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_reactivate_user/patch_reactivate_user_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_reactivate_user/patch_reactivate_user_response_model.dart';

final providersListRepositoryProvider = Provider<ProvidersListRepository>(
  (ref) => ProvidersListRepository(),
);

class ProvidersListRepository {
  /// Fetch list of providers with filters and pagination
  Future<GetProvidersListResponseModel> fetchProviders(
    GetProvidersListRequestModel filters,
  ) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.adminProviders,
        queryParameters: filters.toJson(),
      );

      debugPrint('Fetch Providers Success: ${response.data}');

      return GetProvidersListResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchProviders): $e');
      rethrow;
    }
  }

  /// Fetch provider details by ID
  Future<GetProvidersDetailResponseModel> fetchProviderDetail(
    GetProvidersDetailRequestModel request,
  ) async {
    try {
      final response = await ApiClient.instance.get(
        '${AppEndpoints.adminProviders}/${request.providerID}',
      );

      debugPrint('Fetch Provider Detail Success: ${response.data}');

      return GetProvidersDetailResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchProviderDetail): $e');
      rethrow;
    }
  }

  /// Deactivate a user (Seeker or Provider)
  Future<PatchDeactivateUserResponseModel> deactivateUser(
    PatchDeactivateUserRequestModel request,
  ) async {
    try {
      final response = await ApiClient.instance.patch(
        '${AppEndpoints.adminUsers}/${request.userID}/deactivate',
      );

      debugPrint('Deactivate User Success: ${response.data}');

      return PatchDeactivateUserResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (deactivateUser): $e');
      rethrow;
    }
  }

  /// Reactivate a user (Seeker or Provider)
  Future<PatchReactivateUserResponseModel> reactivateUser(
    PatchReactivateUserRequestModel request,
  ) async {
    try {
      final response = await ApiClient.instance.patch(
        '${AppEndpoints.adminUsers}/${request.userID}/reactivate',
      );

      debugPrint('Reactivate User Success: ${response.data}');

      return PatchReactivateUserResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (reactivateUser): $e');
      rethrow;
    }
  }
}
