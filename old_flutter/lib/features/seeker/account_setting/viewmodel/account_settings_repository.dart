import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/utils/extensions.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/send_otp/send_otp_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/send_otp/send_otp_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/verify_otp/verify_otp_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/verify_otp/verify_otp_response.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_repository.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_set_card_default/patch_set_card_default_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/delete_card/delete_card_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/delete_card/delete_card_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/add_card/add_card_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/add_card/add_card_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/create_profile/create_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/create_profile/create_profile_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_cards/get_cards_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_cards/get_cards_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_cards/get_cards_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_notification_settings/get_notification_settings_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_notification_settings/get_notification_settings_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_profile/get_profile_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_profile/get_profile_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_notification_settings/patch_notification_settings_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_notification_settings/patch_notification_settings_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_profile/patch_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_profile/patch_profile_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_set_card_default/patch_set_card_default_request.dart';

final accountSettingsRepositoryProvider = Provider<AccountSettingsRepository>(
  (ref) => AccountSettingsRepository(),
);

class AccountSettingsRepository {
  Future<DeleteCardResponse> deleteCard({
    required DeleteCardRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.delete(
        AppEndpoints.seekerDeleteCard.replaceAll('{id}', request.cardID),
      );
      debugPrint('Delete Card Success: ${response.data}');
      return DeleteCardResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Repository Error (deleteCard): $e');
      rethrow;
    }
  }

  Future<List<GetCardsResponseData>> getCardsList({
    required GetCardsRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(AppEndpoints.seekerMyCards);
      debugPrint('Get Cards List Success: ${response.data}');
      final cardsResponse = GetCardsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
      return cardsResponse.data ?? [];
    } catch (e) {
      debugPrint('Repository Error (getCardsList): $e');
      rethrow;
    }
  }

  Future<GetProfileResponse?> getProfile() async {
    final fallback = GetProfileResponse(
      data: _getFallbackProfile(),
      message: "Data backed from supabase client",
    );

    try {
      final response = await ApiClient.instance.get(AppEndpoints.myProfile);
      debugPrint('Get Profile Success: ${response.data}');

      final responseData = response.data as Map<String, dynamic>;
      responseData['data']['email'] =
          Supabase.instance.client.auth.currentUser?.email ?? '';

      final profileData = GetProfileResponse.fromJson(responseData);

      if (profileData.isProfileComplete()) {
        return profileData;
      }
      return fallback;
    } catch (e) {
      debugPrint(
        'Get Profile API failed (404 or connection error), using fallback: $e',
      );
      return fallback;
    }
  }

  /// Retrieves basic user info from Supabase Auth metadata if the backend profile is missing.
  GetProfileResponseData? _getFallbackProfile() {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      final meta = user.userMetadata;

      // Prefer explicit first_name / last_name keys (email+password signup).
      // Fall back to splitting full_name (OAuth / Google signup).
      final rawFirst = meta?['first_name'] as String? ?? '';
      final rawLast = meta?['last_name'] as String? ?? '';
      final fullName = meta?['full_name'] as String? ?? '';

      final firstName = rawFirst.isNotEmpty
          ? rawFirst
          : fullName.isNotEmpty
          ? fullName.split(' ').first
          : '';
      final lastName = rawLast.isNotEmpty
          ? rawLast
          : fullName.contains(' ')
          ? fullName.split(' ').skip(1).join(' ')
          : '';

      return GetProfileResponseData(
        firstName: firstName,
        lastName: lastName,
        email: user.email ?? '',
        phone: null,
        avatarUrl: null,
        dateOfBirth: null,
        streetAddress: null,
        suburb: null,
        state: null,
        postcode: null,
        country: null,
      );
    }
    return null;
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

  Future<PatchSetCardDefaultResponse> patchDefaultCard({
    required PatchSetCardDefaultRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.patch(
        AppEndpoints.seekerSetDefaultCard.replaceAll('{id}', request.cardID),
        data: request.toBodyJson(), // Assuming toBodyJson() is correct
      );
      debugPrint('Patch Default Card Success: ${response.data}');
      return PatchSetCardDefaultResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (patchDefaultCard): $e');
      rethrow;
    }
  }

  Future<bool> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    bool isSuccess;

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
    final updateResponse = await supabase.auth.updateUser(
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

    if (updateResponse.isEmpty) {
      isSuccess = false;
    } else {
      isSuccess = true;
    }

    return isSuccess;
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

  Future<AddCardResponse> addCard({required AddCardRequest request}) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.seekerMyCardsAdd,
      );
      debugPrint('Add Card Success: ${response.data}');
      return AddCardResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Repository Error (addCard): $e');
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

  Future<SendOtpResponse> sendOTP({required SendOtpRequest request}) async {
    try {
      final response = await ApiClient.instance.post(AppEndpoints.sendOTP);
      return SendOtpResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Repository Error (sendOTP): $e');
      rethrow;
    }
  }

  Future<VerifyOtpResponse> verifyOTP({
    required VerifyOtpRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.verifyOTP,
        data: request.toBodyJson(),
      );
      return VerifyOtpResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Repository Error (verifyOTP): $e');
      rethrow;
    }
  }
}
