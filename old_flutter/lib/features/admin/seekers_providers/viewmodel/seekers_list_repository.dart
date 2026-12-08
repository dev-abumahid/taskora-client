import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_seekers_list/get_seekers_list_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_seekers_detail/get_seekers_detail_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_seekers_detail/get_seekers_detail_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_seekers_list/get_seeekrs_list_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_deactivate_user/patch_deactivate_user_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_deactivate_user/patch_deactivate_user_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_reactivate_user/patch_reactivate_user_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_reactivate_user/patch_reactivate_user_response_model.dart';

final seekersListRepositoryProvider = Provider<SeekersListRepository>(
  (ref) => SeekersListRepository(),
);

class SeekersListRepository {
  /// Fetch list of seekers with filters and pagination
  Future<GetSeekersListResponseModel> fetchSeekers(
    GetSeekersListRequestModel filters,
  ) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.adminSeekers,
        queryParameters: filters.toJson(),
      );

      debugPrint('Fetch Seekers Success: ${response.data}');

      return GetSeekersListResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchSeekers): $e');
      rethrow;
    }
  }

  /// Fetch seeker details by ID
  Future<GetSeekersDetailResponseModel> fetchSeekerDetail(
    GetSeekersDetailRequestModel request,
  ) async {
    try {
      final response = await ApiClient.instance.get(
        '${AppEndpoints.adminSeekers}/${request.seekerID}',
      );

      debugPrint('Fetch Seeker Detail Success: ${response.data}');

      return GetSeekersDetailResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchSeekerDetail): $e');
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
