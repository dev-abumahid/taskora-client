import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_stripe_status/get_stripe_status_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_notification_settings/get_notification_settings_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_bank_details/patch_bank_details_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_notification_settings/patch_notification_settings_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_profile/patch_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_bank_details/post_bank_details_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_stripe_onboard/post_stripe_onboard_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/create_profile/create_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/create_profile/create_profile_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_profile/get_profile_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_bank_details/get_bank_details_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_certifications_list/get_certifications_list_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_bank_details/patch_bank_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_certification/patch_certification_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_bank_details/post_bank_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_certification/post_certification_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/viewmodel/account_settings_provider_repository.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_professional_details/get_professional_details_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_professional_details/post_professional_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_professional_details/patch_professional_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_work_info/get_work_info_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_work_info/post_work_info_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_work_info/patch_work_info_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_employees/get_employees_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_employee/post_employee_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_employee/patch_employee_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_response.dart';

final accountSettingsProviderViewModelProvider =
    AsyncNotifierProvider<AccountSettingsViewModel, void>(
      AccountSettingsViewModel.new,
    );

class AccountSettingsViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    return null;
  }

  Future<GetProfileResponse?> getProfile() async {
    try {
      return await ref
          .read(accountSettingsProviderRepositoryProvider)
          .getProfile();
    } catch (_) {
      return null;
    }
  }

  Future<AsyncValue<void>> updateProfile({
    required PatchProfileRequest request,
  }) async {
    await Future.delayed(Duration.zero);

    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsProviderRepositoryProvider)
          .patchProfile(request: request);
      return null;
    });
    state = result;
    return result;
  }

  Future<GetNotificationSettingsResponseData?> getNotificationSettings() async {
    try {
      final result = await ref
          .read(accountSettingsProviderRepositoryProvider)
          .getNotificationSetting();
      return result;
    } catch (_) {
      return null;
    }
  }

  Future<AsyncValue<void>> updateNotificationSetting({
    required PatchNotificationSettingsRequest requestBody,
  }) async {
    await Future.delayed(Duration.zero);

    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsProviderRepositoryProvider)
          .patchNotificationSetting(request: requestBody);
      return null;
    });
    state = result;
    return result;
  }

  Future<GetBankDetailsResponseData?> getBankDetail() async {
    try {
      return await ref
          .read(accountSettingsProviderRepositoryProvider)
          .getBankDetail();
    } catch (_) {
      return null;
    }
  }

  Future<PostBankDetailsResponse?> createBankDetail({
    required PostBankDetailsRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();

    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsProviderRepositoryProvider)
          .createBankDetail(request: request);
    });

    // Reset notifier state back to idle
    state = const AsyncData(null);

    // Rethrow any errors so your view's catch block handles it
    if (result.hasError) throw result.error!;
    return result.value; // This now correctly matches PostBankDetailsResponse?
  }

  Future<PatchBankDetailsResponse?> updateBankDetail({
    required PatchBankDetailsRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();

    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsProviderRepositoryProvider)
          .updateBankDetail(request: request);
    });

    // Reset notifier state back to idle
    state = const AsyncData(null);

    // Rethrow any errors so your view's catch block handles it
    if (result.hasError) throw result.error!;
    return result.value; // This now correctly matches PatchBankDetailsResponse?
  }

  Future<List<GetCertificationsListResponseData>?>
  getCertificationList() async {
    try {
      return await ref
          .read(accountSettingsProviderRepositoryProvider)
          .getCertificationList();
    } catch (_) {
      return null;
    }
  }

  Future<AsyncValue<void>> createCertification({
    required PostCertificationRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsProviderRepositoryProvider)
          .createCertification(request: request);
      return null;
    });
    state = result;
    return result;
  }

  Future<AsyncValue<void>> updateCertification({
    required PatchCertificationRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsProviderRepositoryProvider)
          .updateCertification(request: request);
      return null;
    });
    state = result;
    return result;
  }

  Future<GetStateResponse?> getStates({
    required GetStateRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsProviderRepositoryProvider)
          .getStates(request: request);
    });
    return result.value;
  }

  Future<GetSuburbResponse?> getSuburbs({
    required GetSuburbRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsProviderRepositoryProvider)
          .getSuburbs(request: request);
    });
    return result.value;
  }

  // Professional Details
  Future<GetProfessionalDetailsResponseData?> getProfessionalDetails() async {
    try {
      return await ref
          .read(accountSettingsProviderRepositoryProvider)
          .getProfessionalDetails();
    } catch (_) {
      return null;
    }
  }

  Future<AsyncValue<void>> saveProfessionalDetails({
    required PostProfessionalDetailsRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsProviderRepositoryProvider)
          .saveProfessionalDetails(request: request);
      return null;
    });
    state = result;
    return result;
  }

  Future<AsyncValue<void>> updateProfessionalDetails({
    required PatchProfessionalDetailsRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsProviderRepositoryProvider)
          .updateProfessionalDetails(request: request);
      return null;
    });
    state = result;
    return result;
  }

  // Work Info
  Future<GetWorkInfoResponseData?> getWorkInfo() async {
    try {
      return await ref
          .read(accountSettingsProviderRepositoryProvider)
          .getWorkInfo();
    } catch (_) {
      return null;
    }
  }

  Future<AsyncValue<void>> saveWorkInfo({
    required PostWorkInfoRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsProviderRepositoryProvider)
          .saveWorkInfo(request: request);
      return null;
    });
    state = result;
    return result;
  }

  Future<AsyncValue<void>> updateWorkInfo({
    required PatchWorkInfoRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsProviderRepositoryProvider)
          .updateWorkInfo(request: request);
      return null;
    });
    state = result;
    return result;
  }

  // Employees
  Future<List<GetEmployeeResponseData>?> getEmployees() async {
    try {
      return await ref
          .read(accountSettingsProviderRepositoryProvider)
          .getEmployees();
    } catch (_) {
      return null;
    }
  }

  Future<AsyncValue<void>> createEmployee({
    required PostEmployeeRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsProviderRepositoryProvider)
          .createEmployee(request: request);
      return null;
    });
    state = result;
    return result;
  }

  Future<AsyncValue<void>> updateEmployee({
    required PatchEmployeeRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsProviderRepositoryProvider)
          .updateEmployee(request: request);
      return null;
    });
    state = result;
    return result;
  }

  Future<AsyncValue<void>> deleteEmployee({required String id}) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsProviderRepositoryProvider)
          .deleteEmployee(id: id);
      return null;
    });
    state = result;
    return result;
  }

  Future<CreateProfileResponse?> createProfile({
    required CreateProfileRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();

    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsProviderRepositoryProvider)
          .createProfile(request: request);
    });
    state = const AsyncData(null);
    return result.value;
  }

  // ==========================================
  // Added Stripe Integration Methods
  // ==========================================

  /// Initiates Stripe onboarding status and explicitly returns the full response instance
  Future<PostStripeOnboardResponse?> postStripeOnboard() async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();

    PostStripeOnboardResponse? responsePayload;

    final result = await AsyncValue.guard(() async {
      final res = await ref
          .read(accountSettingsProviderRepositoryProvider)
          .postStripeOnboard();
      responsePayload = res; // Capture payload data internally
      return null;
    });

    state = const AsyncData(
      null,
    ); // Reset global loading state to normal data stream

    if (result.hasError) {
      throw result.error!;
    }

    return responsePayload; // Explicitly return the response object to the view layer
  }

  /// Retrieves the active Stripe verification layout configuration metrics
  Future<GetStripeStatusResponseData?> getStripeStatus() async {
    try {
      return await ref
          .read(accountSettingsProviderRepositoryProvider)
          .getStripeStatus();
    } catch (_) {
      return null;
    }
  }
}
