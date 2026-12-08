import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/create_profile/create_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/create_profile/create_profile_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_response.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_repository.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_notification_settings/get_notification_settings_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_notification_settings/get_notification_settings_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_profile/get_profile_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_profile/get_profile_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_notification_settings/patch_notification_settings_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_notification_settings/patch_notification_settings_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_profile/patch_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_profile/patch_profile_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_bank_details/get_bank_details_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_bank_details/get_bank_details_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_bank_details/post_bank_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_bank_details/post_bank_details_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_bank_details/patch_bank_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_bank_details/patch_bank_details_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_certifications_list/get_certifications_list_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_certifications_list/get_certifications_list_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_certification/post_certification_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_certification/post_certification_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_certification/patch_certification_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_certification/patch_certification_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_professional_details/get_professional_details_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_professional_details/get_professional_details_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_professional_details/post_professional_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_professional_details/post_professional_details_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_professional_details/patch_professional_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_professional_details/patch_professional_details_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_work_info/get_work_info_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_work_info/get_work_info_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_work_info/post_work_info_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_work_info/post_work_info_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_work_info/patch_work_info_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_work_info/patch_work_info_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_employees/get_employees_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_employees/get_employees_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_employee/post_employee_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_employee/post_employee_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_employee/patch_employee_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_employee/patch_employee_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/delete_employee/delete_employee_response.dart';

final accountSettingsRepositoryProvider = Provider<AccountSettingsRepository>(
  (ref) => AccountSettingsRepository(),
);

class AccountSettingsRepository {
  Future<GetProfileResponseData?> getProfile() async {
    try {
      final response = await ApiClient.instance.get(AppEndpoints.myProfile);
      debugPrint('Get Profile Success: ${response.data}');
      final profileData = GetProfileResponse.fromJson(
        response.data as Map<String, dynamic>,
      ).data;

      final supabaseEmail = Supabase.instance.client.auth.currentUser?.email;

      if (profileData != null) {
        return GetProfileResponseData(
          firstName: profileData.firstName,
          lastName: profileData.lastName,
          email: supabaseEmail ?? profileData.email,
          phone: profileData.phone,
          avatarUrl: profileData.avatarUrl,
          dateOfBirth: profileData.dateOfBirth,
          streetAddress: profileData.streetAddress,
          suburb: profileData.suburb,
          state: profileData.state,
          postcode: profileData.postcode,
          country: profileData.country,
        );
      }
      return profileData;
    } catch (e) {
      // TODO: Handle API error more gracefully, e.g., throw a custom exception
      debugPrint('Repository Error (getProfile): $e');
      rethrow;
    }
  }

  Future<PatchProfileResponse> patchProfile({
    required PatchProfileRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.patch(
        AppEndpoints.myProfilePatch,
        data: request.toJson(),
      );
      debugPrint('Patch Profile Success: ${response.data}');
      return PatchProfileResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (patchProfile): $e');
      rethrow;
    }
  }

  Future<GetNotificationSettingsResponseData?> getNotificationSetting() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.myNotificationSettings,
      );
      debugPrint('Get Notification Setting Success: ${response.data}');
      return GetNotificationSettingsResponse.fromJson(
        response.data as Map<String, dynamic>,
      ).data;
    } catch (e) {
      // TODO: Handle API error more gracefully, e.g., throw a custom exception
      debugPrint('Repository Error (getNotificationSetting): $e');
      rethrow;
    }
  }

  Future<PatchNotificationSettingsResponse?> patchNotificationSetting({
    required PatchNotificationSettingsRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.patch(
        AppEndpoints.myNotificationSettings,
        data: request.toJson(),
      );
      debugPrint('Patch Notification Setting Success: ${response.data}');
      return PatchNotificationSettingsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      // TODO: Handle API error more gracefully, e.g., throw a custom exception
      debugPrint('Repository Error (patchNotificationSetting): $e');
      rethrow;
    }
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null || user.email == null) {
      throw Exception("User not logged in");
    }

    final isGoogleOnly = AuthRepository.isGoogleOnlyUser(user);

    // 1. Re-authenticate (verify current password) for email/password users
    if (!isGoogleOnly || currentPassword.isNotEmpty) {
      final res = await supabase.auth.signInWithPassword(
        email: user.email!,
        password: currentPassword,
      );

      if (res.session == null) {
        throw Exception("Current password is incorrect");
      }
    }

    // 2. Update password
    await supabase.auth.updateUser(
      UserAttributes(
        password: newPassword,
        currentPassword: (!isGoogleOnly || currentPassword.isNotEmpty)
            ? currentPassword
            : null,
        data: {
          'password_changed_at': DateTime.now().toUtc().toIso8601String(),
          'has_password': true,
        },
      ),
    );
  }

  Future<GetBankDetailsResponseData?> getBankDetail() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providerBankDetails,
      );
      return GetBankDetailsResponse.fromJson(
        response.data as Map<String, dynamic>,
      ).data;
    } catch (e) {
      debugPrint('Repository Error (getBankDetail): $e');
      rethrow;
    }
  }

  Future<PostBankDetailsResponse> createBankDetail({
    required PostBankDetailsRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.providerBankDetails,
        data: request.toJson(),
      );
      return PostBankDetailsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (createBankDetail): $e');
      rethrow;
    }
  }

  Future<PatchBankDetailsResponse> updateBankDetail({
    required PatchBankDetailsRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.patch(
        AppEndpoints.providerBankDetails,
        data: request.toJson(),
      );
      return PatchBankDetailsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (updateBankDetail): $e');
      rethrow;
    }
  }

  Future<List<GetCertificationsListResponseData>?>
  getCertificationList() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providerCertification,
      );
      return GetCertificationsListResponse.fromJson(
        response.data as Map<String, dynamic>,
      ).data;
    } catch (e) {
      debugPrint('Repository Error (getCertificationList): $e');
      rethrow;
    }
  }

  Future<PostCertificationResponse> createCertification({
    required PostCertificationRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.providerCertification,
        data: request.toJson(),
      );
      return PostCertificationResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (createCertification): $e');
      rethrow;
    }
  }

  Future<PatchCertificationResponse> updateCertification({
    required PatchCertificationRequest request,
  }) async {
    try {
      // Assuming the endpoint for patching a specific certification includes the ID
      final response = await ApiClient.instance.patch(
        '${AppEndpoints.providerCertification}/${request.id}',
        data: request.toBodyJson(),
      );
      return PatchCertificationResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (updateCertification): $e');
      rethrow;
    }
  }

  Future<GetStateResponse> getStates({required GetStateRequest request}) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.getStates,
        queryParameters: request.toJson(),
      );
      return GetStateResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Repository Error (getStates): $e');
      rethrow;
    }
  }

  Future<GetSuburbResponse> getSuburbs({
    required GetSuburbRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.getSuburbs,
        queryParameters: request.toJson(),
      );
      return GetSuburbResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Repository Error (getSuburbs): $e');
      rethrow;
    }
  }

  // Professional Details
  Future<GetProfessionalDetailsResponseData?> getProfessionalDetails() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providerProfessionalDetails,
      );
      return GetProfessionalDetailsResponse.fromJson(
        response.data as Map<String, dynamic>,
      ).data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        debugPrint(
          'getProfessionalDetails: no record found (404), treating as empty',
        );
        return null;
      }
      debugPrint('Repository Error (getProfessionalDetails): $e');
      rethrow;
    } catch (e) {
      debugPrint('Repository Error (getProfessionalDetails): $e');
      rethrow;
    }
  }

  Future<PostProfessionalDetailsResponse> saveProfessionalDetails({
    required PostProfessionalDetailsRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.providerProfessionalDetails,
        data: request.toJson(),
      );
      return PostProfessionalDetailsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (saveProfessionalDetails): $e');
      rethrow;
    }
  }

  Future<PatchProfessionalDetailsResponse> updateProfessionalDetails({
    required PatchProfessionalDetailsRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.patch(
        AppEndpoints.providerProfessionalDetails,
        data: request.toJson(),
      );
      return PatchProfessionalDetailsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (updateProfessionalDetails): $e');
      rethrow;
    }
  }

  // Work Info
  Future<GetWorkInfoResponseData?> getWorkInfo() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providerWorkInfo,
      );
      return GetWorkInfoResponse.fromJson(
        response.data as Map<String, dynamic>,
      ).data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        debugPrint('getWorkInfo: no record found (404), treating as empty');
        return null;
      }
      debugPrint('Repository Error (getWorkInfo): $e');
      rethrow;
    } catch (e) {
      debugPrint('Repository Error (getWorkInfo): $e');
      rethrow;
    }
  }

  Future<PostWorkInfoResponse> saveWorkInfo({
    required PostWorkInfoRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.providerWorkInfo,
        data: request.toJson(),
      );
      return PostWorkInfoResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (saveWorkInfo): $e');
      rethrow;
    }
  }

  Future<PatchWorkInfoResponse> updateWorkInfo({
    required PatchWorkInfoRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.patch(
        AppEndpoints.providerWorkInfo,
        data: request.toJson(),
      );
      return PatchWorkInfoResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (updateWorkInfo): $e');
      rethrow;
    }
  }

  // Employees
  Future<List<GetEmployeeResponseData>?> getEmployees() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providerEmployees,
      );
      // API returns array directly or wrapped
      if (response.data is List) {
        return (response.data as List)
            .map(
              (e) =>
                  GetEmployeeResponseData.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      }
      return GetEmployeesResponse.fromJson(
        response.data as Map<String, dynamic>,
      ).data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        debugPrint('getEmployees: no record found (404), treating as empty');
        return [];
      }
      debugPrint('Repository Error (getEmployees): $e');
      rethrow;
    } catch (e) {
      debugPrint('Repository Error (getEmployees): $e');
      rethrow;
    }
  }

  Future<PostEmployeeResponse> createEmployee({
    required PostEmployeeRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.providerEmployees,
        data: request.toJson(),
      );
      return PostEmployeeResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (createEmployee): $e');
      rethrow;
    }
  }

  Future<PatchEmployeeResponse> updateEmployee({
    required PatchEmployeeRequest request,
  }) async {
    try {
      final endpoint = AppEndpoints.providerEmployeeById.replaceFirst(
        '{id}',
        request.id,
      );
      final response = await ApiClient.instance.patch(
        endpoint,
        data: request.toBodyJson(),
      );
      return PatchEmployeeResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (updateEmployee): $e');
      rethrow;
    }
  }

  Future<DeleteEmployeeResponse> deleteEmployee({required String id}) async {
    try {
      final endpoint = AppEndpoints.providerEmployeeById.replaceFirst(
        '{id}',
        id,
      );
      final response = await ApiClient.instance.delete(endpoint);
      return DeleteEmployeeResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (deleteEmployee): $e');
      rethrow;
    }
  }

  Future<CreateProfileResponse> createProfile({
    required CreateProfileRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.myCreateProfile,
        data: request.toJson(),
      );
      debugPrint('Create Profile Success: ${response.data}');
      return CreateProfileResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        debugPrint(
          'createProfile returned 409 — falling back to PATCH /me/profile',
        );
        final patchRequest = PatchProfileRequest(
          firstName: request.firstName,
          lastName: request.lastName,
          phone: request.phone,
          avatarUrl: request.avatarUrl,
          dateOfBirth: request.dateOfBirth,
          streetAddress: request.streetAddress,
          suburb: request.suburb,
          state: request.state,
          postcode: request.postcode,
          country: request.country,
        );
        final patchResponse = await ApiClient.instance.patch(
          AppEndpoints.myProfilePatch,
          data: patchRequest.toJson(),
        );
        return CreateProfileResponse.fromJson(
          patchResponse.data as Map<String, dynamic>,
        );
      }
      debugPrint('Repository Error (createProfile): $e');
      rethrow;
    } catch (e) {
      debugPrint('Repository Error (createProfile): $e');
      rethrow;
    }
  }
}
