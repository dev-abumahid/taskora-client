import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_seekers_detail/get_seekers_detail_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_seekers_detail/get_seekers_detail_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_seekers_list/get_seekers_list_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_seekers_list/get_seekers_list_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/viewmodel/seekers_list_repository.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_deactivate_user/patch_deactivate_user_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_deactivate_user/patch_deactivate_user_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_reactivate_user/patch_reactivate_user_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/patch_reactivate_user/patch_reactivate_user_response_model.dart';

final seekersListViewModelProvider =
    AsyncNotifierProvider<SeekersListViewModel, GetSeekersListResponseData?>(
      SeekersListViewModel.new,
    );

class SeekersListViewModel extends AsyncNotifier<GetSeekersListResponseData?> {
  GetSeekersListRequestModel _filters = GetSeekersListRequestModel(
    limit: AppConstants.defaultLimitSize,
  );

  @override
  Future<GetSeekersListResponseData?> build() async {
    return _fetchSeekers();
  }

  Future<GetSeekersListResponseData?> _fetchSeekers() async {
    final repo = ref.read(seekersListRepositoryProvider);
    final res = await repo.fetchSeekers(_filters);
    return res.data;
  }

  Future<void> updateFilters({
    int? page,
    int? limit,
    String? search,
    bool? isActive,
    String? sortBy,
    String? order,
  }) async {
    _filters = _filters.copyWith(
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
    state = await AsyncValue.guard(() => _fetchSeekers());
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchSeekers());
  }

  /// Fetch seeker details by ID
  Future<GetSeekersDetailResponseData> fetchSeekerDetail(
    String seekerID,
  ) async {
    final repo = ref.read(seekersListRepositoryProvider);
    final request = GetSeekersDetailRequestModel(seekerID: seekerID);
    final res = await repo.fetchSeekerDetail(request);
    return res.data;
  }

  /// Deactivate a user
  Future<PatchDeactivateUserResponseModel> deactivateUser(String userID) async {
    final repo = ref.read(seekersListRepositoryProvider);
    final request = PatchDeactivateUserRequestModel(userID: userID);
    final res = await repo.deactivateUser(request);
    state = await AsyncValue.guard(() => _fetchSeekers());
    return res;
  }

  /// Reactivate a user
  Future<PatchReactivateUserResponseModel> reactivateUser(String userID) async {
    final repo = ref.read(seekersListRepositoryProvider);
    final request = PatchReactivateUserRequestModel(userID: userID);
    final res = await repo.reactivateUser(request);
    state = await AsyncValue.guard(() => _fetchSeekers());
    return res;
  }
}
