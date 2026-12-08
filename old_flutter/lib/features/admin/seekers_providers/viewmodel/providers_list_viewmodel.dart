import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_providers_detail/get_providers_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_providers_list/get_providers_list_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_providers_list/get_providers_list_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_providers_detail/get_providers_detail_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/viewmodel/providers_list_repository.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_deactivate_user/patch_deactivate_user_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_deactivate_user/patch_deactivate_user_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_reactivate_user/patch_reactivate_user_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_reactivate_user/patch_reactivate_user_response_model.dart';

final providersListViewModelProvider =
    AsyncNotifierProvider<
      ProvidersListViewModel,
      GetProvidersListResponseData?
    >(ProvidersListViewModel.new);

GetProvidersListRequestModel _providerFilters = GetProvidersListRequestModel(
  limit: AppConstants.defaultLimitSize,
);

class ProvidersListViewModel
    extends AsyncNotifier<GetProvidersListResponseData?> {
  @override
  Future<GetProvidersListResponseData?> build() async {
    return fetchProviders();
  }

  Future<GetProvidersListResponseData?> fetchProviders() async {
    final repo = ref.read(providersListRepositoryProvider);
    final res = await repo.fetchProviders(_providerFilters);
    return res.data;
  }

  Future<void> updateProviderFilters({
    int? page,
    int? limit,
    String? search,
    bool? isActive,
    String? sortBy,
    String? order,
  }) async {
    _providerFilters = _providerFilters.copyWith(
      page: page,
      limit: limit,
      search: search != null ? () => search : null,
      isActive:
          isActive != null ||
              (isActive == null && page == null && limit == null)
          ? () => isActive
          : null,
      sortBy: sortBy,
      order: order,
    );
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => fetchProviders());
  }

  Future<GetProvidersDetailResponseData> fetchProviderDetail(
    String providerID,
  ) async {
    final repo = ref.read(providersListRepositoryProvider);
    final request = GetProvidersDetailRequestModel(providerID: providerID);
    final res = await repo.fetchProviderDetail(request);
    // Note: If repo.fetchProviderDetail is still returning GetSeekersDetailResponseData,
    // the repository method signature needs to be updated to GetProvidersDetailResponseData.
    return res.data;
  }

  /// Deactivate a user
  Future<PatchDeactivateUserResponseModel> deactivateUser(String userID) async {
    final repo = ref.read(providersListRepositoryProvider);
    final request = PatchDeactivateUserRequestModel(userID: userID);
    final res = await repo.deactivateUser(request);
    state = await AsyncValue.guard(() => fetchProviders());
    return res;
  }

  /// Reactivate a user
  Future<PatchReactivateUserResponseModel> reactivateUser(String userID) async {
    final repo = ref.read(providersListRepositoryProvider);
    final request = PatchReactivateUserRequestModel(userID: userID);
    final res = await repo.reactivateUser(request);
    state = await AsyncValue.guard(() => fetchProviders());
    return res;
  }
}
