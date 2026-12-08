import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_bank_details/patch_bank_details_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_bank_details/post_bank_details_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/create_profile/create_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/create_profile/create_profile_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_bank_details/get_bank_details_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_certifications_list/get_certifications_list_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_bank_details/patch_bank_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_certification/patch_certification_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_bank_details/post_bank_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_certification/post_certification_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_notification_settings/get_notification_settings_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_profile/get_profile_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_notification_settings/patch_notification_settings_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_profile/patch_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/viewmodel/account_settings_repository.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_professional_details/get_professional_details_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_professional_details/post_professional_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_professional_details/patch_professional_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_work_info/get_work_info_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_work_info/post_work_info_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_work_info/patch_work_info_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_employees/get_employees_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_employee/post_employee_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_employee/patch_employee_request.dart';

final accountSettingsViewModelProvider =
    AsyncNotifierProvider<AccountSettingsViewModel, void>(
      AccountSettingsViewModel.new,
    );

class AccountSettingsViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    return null;
  }

  Future<GetProfileResponseData?> getProfile() async {
    try {
      return await ref.read(accountSettingsRepositoryProvider).getProfile();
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
          .read(accountSettingsRepositoryProvider)
          .patchProfile(request: request);
      return null;
    });
    state = result;
    return result;
  }

  Future<GetNotificationSettingsResponseData?> getNotificationSettings() async {
    try {
      return await ref
          .read(accountSettingsRepositoryProvider)
          .getNotificationSetting();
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
          .read(accountSettingsRepositoryProvider)
          .patchNotificationSetting(request: requestBody);
      return null;
    });
    state = result;
    return result;
  }

  Future<AsyncValue<void>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await Future.delayed(Duration.zero);

    // Local validation
    if (newPassword != confirmPassword) {
      final errorResult = AsyncError<void>(
        "New password and confirm password do not match",
        StackTrace.current,
      );
      state = errorResult;
      return errorResult;
    }

    if (newPassword.length < 8) {
      final errorResult = AsyncError<void>(
        "Password must be at least 8 characters",
        StackTrace.current,
      );
      state = errorResult;
      return errorResult;
    }

    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(accountSettingsRepositoryProvider)
          .updatePassword(
            currentPassword: currentPassword,
            newPassword: newPassword,
          );
      return null;
    });
    state = result;
    return result;
  }

  Future<GetBankDetailsResponseData?> getBankDetail() async {
    try {
      return await ref.read(accountSettingsRepositoryProvider).getBankDetail();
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
          .read(accountSettingsRepositoryProvider)
          .createBankDetail(request: request);
    });

    // Reset notifier state back to idle
    state = const AsyncData(null);

    // Rethrow any errors so your view's catch block handles it
    if (result.hasError) throw result.error!;
    return result.value;
  }

  Future<PatchBankDetailsResponse?> updateBankDetail({
    required PatchBankDetailsRequest request,
  }) async {
    await Future.delayed(Duration.zero);
    state = const AsyncLoading();

    final result = await AsyncValue.guard(() async {
      return await ref
          .read(accountSettingsRepositoryProvider)
          .updateBankDetail(request: request);
    });

    // Reset notifier state back to idle
    state = const AsyncData(null);

    // Rethrow any errors so your view's catch block handles it
    if (result.hasError) throw result.error!;
    return result.value;
  }

  Future<List<GetCertificationsListResponseData>?>
  getCertificationList() async {
    try {
      return await ref
          .read(accountSettingsRepositoryProvider)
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
          .read(accountSettingsRepositoryProvider)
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
          .read(accountSettingsRepositoryProvider)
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
          .read(accountSettingsRepositoryProvider)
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
          .read(accountSettingsRepositoryProvider)
          .getSuburbs(request: request);
    });
    return result.value;
  }

  // Professional Details
  Future<GetProfessionalDetailsResponseData?> getProfessionalDetails() async {
    try {
      return await ref
          .read(accountSettingsRepositoryProvider)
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
          .read(accountSettingsRepositoryProvider)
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
          .read(accountSettingsRepositoryProvider)
          .updateProfessionalDetails(request: request);
      return null;
    });
    state = result;
    return result;
  }

  // Work Info
  Future<GetWorkInfoResponseData?> getWorkInfo() async {
    try {
      return await ref.read(accountSettingsRepositoryProvider).getWorkInfo();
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
          .read(accountSettingsRepositoryProvider)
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
          .read(accountSettingsRepositoryProvider)
          .updateWorkInfo(request: request);
      return null;
    });
    state = result;
    return result;
  }

  // Employees
  Future<List<GetEmployeeResponseData>?> getEmployees() async {
    try {
      return await ref.read(accountSettingsRepositoryProvider).getEmployees();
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
          .read(accountSettingsRepositoryProvider)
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
          .read(accountSettingsRepositoryProvider)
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
      await ref.read(accountSettingsRepositoryProvider).deleteEmployee(id: id);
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
          .read(accountSettingsRepositoryProvider)
          .createProfile(request: request);
    });
    state = const AsyncData(null);
    return result.value;
  }
}
