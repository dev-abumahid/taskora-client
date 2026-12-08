import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/add_card/add_card_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/add_card/add_card_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/create_profile/create_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/create_profile/create_profile_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/delete_card/delete_card_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_cards/get_cards_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_cards/get_cards_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_profile/get_profile_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_notification_settings/patch_notification_settings_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_profile/patch_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_profile/patch_profile_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_set_card_default/patch_set_card_default_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/send_otp/send_otp_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/send_otp/send_otp_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/verify_otp/verify_otp_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/verify_otp/verify_otp_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/viewmodel/account_settings_repository.dart';

final accountSettingsViewModelProvider =
    AsyncNotifierProvider<AccountSettingsViewModel, void>(
      AccountSettingsViewModel.new,
    );

class AccountSettingsViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    return null;
  }

  Future<GetProfileResponse?> getProfile() async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();

    try {
      final profileData = await ref
          .read(accountSettingsRepositoryProvider)
          .getProfile();

      state = const AsyncData(null);

      return profileData;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<List<GetCardsResponseData>?> getCardsList() async {
    await Future.delayed(Duration.zero);
    if (state.isLoading) return null;

    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsRepositoryProvider)
          .getCardsList(request: GetCardsRequest());
    });

    state = const AsyncData(null);

    if (result.hasError) throw result.error!;
    return result.value;
  }

  // --- MUTATION METHODS (PATCH / POST) REFACTORED TO RETURN DATA TO VIEW ---

  Future<PatchProfileResponse?> updateProfile({
    required PatchProfileRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();

    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsRepositoryProvider)
          .patchProfile(request: request);
    });

    // Reset notifier state to idle
    state = const AsyncData(null);

    // If there was an API or parsing error, throw it so the View's try-catch catches it
    if (result.hasError) throw result.error!;
    return result.value;
  }

  Future<void> changeDefaultCard({
    required PatchSetCardDefaultRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();

    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsRepositoryProvider)
          .patchDefaultCard(request: request);
      return null;
    });

    state = const AsyncData(null);
    if (result.hasError) throw result.error!;
  }

  Future<AddCardResponse?> openStripeAddCard() async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();

    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsRepositoryProvider)
          .addCard(request: AddCardRequest());
    });

    // Reset notifier state to idle
    state = const AsyncData(null);

    // Throw errors caught during the setup or API call to your View layer
    if (result.hasError) throw result.error!;
    return result.value;
  }

  Future<void> removeCard({required DeleteCardRequest request}) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();

    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsRepositoryProvider)
          .deleteCard(request: request);
      return null;
    });

    state = const AsyncData(null);
    if (result.hasError) throw result.error!;
  }

  Future<void> updateNotificationSetting({
    required PatchNotificationSettingsRequest requestBody,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();

    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsRepositoryProvider)
          .patchNotificationSetting(request: requestBody);
      return null;
    });

    state = const AsyncData(null);
    if (result.hasError) throw result.error!;
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await Future.delayed(Duration.zero);

    if (newPassword != confirmPassword) {
      throw Exception("New password and confirm password do not match");
    }

    if (newPassword.length < 6) {
      throw Exception("Password must be at least 6 characters");
    }

    state = const AsyncLoading();
    try {
      final res = await ref
          .read(accountSettingsRepositoryProvider)
          .updatePassword(
            currentPassword: currentPassword,
            newPassword: newPassword,
          );
      return res;
    } finally {
      state = const AsyncData(null);
    }
  }

  Future<CreateProfileResponse?> createProfile({
    required CreateProfileRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();

    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsRepositoryProvider)
          .createProfile(request: request);
    });

    state = const AsyncData(null);
    if (result.hasError) throw result.error!;
    return result.value;
  }

  // --- UTILITY METHODS ---

  Future<GetStateResponse?> getStates({
    required GetStateRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsRepositoryProvider)
          .getStates(request: request);
    });
    if (result.hasError) throw result.error!;
    return result.value;
  }

  Future<GetSuburbResponse?> getSuburbs({
    required GetSuburbRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsRepositoryProvider)
          .getSuburbs(request: request);
    });
    if (result.hasError) throw result.error!;
    return result.value;
  }

  Future<SendOtpResponse?> sendOTP({required SendOtpRequest request}) async {
    await Future.delayed(Duration.zero);
    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsRepositoryProvider)
          .sendOTP(request: request);
    });
    if (result.hasError) throw result.error!;
    return result.value;
  }

  Future<VerifyOtpResponse?> verifyOTP({
    required VerifyOtpRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsRepositoryProvider)
          .verifyOTP(request: request);
    });
    if (result.hasError) throw result.error!;
    return result.value;
  }
}
