import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/seeker/booking/model/seeker_booking_detail.dart';
import 'package:service_marketplace_au_frontend/features/seeker/booking/model/seeker_booking_list_item.dart';
import 'package:service_marketplace_au_frontend/features/seeker/booking/viewmodel/seeker_booking_repository.dart';

final seekerBookingViewModelProvider =
    AsyncNotifierProvider<SeekerBookingViewModel, void>(
      SeekerBookingViewModel.new,
    );

class SeekerBookingViewModel extends AsyncNotifier<void> {
  SeekerBookingRepository get _repo =>
      ref.read(seekerBookingRepositoryProvider);

  @override
  Future<void> build() async {}

  Future<({List<SeekerBookingListItem> items, int total})> getBookings({
    int page = 1,
    String? status,
  }) async {
    return await _repo.getBookings(
      page: page,
      limit: AppConstants.defaultLimitSize,
      status: status,
    );
  }

  Future<SeekerBookingDetail?> getBookingDetail(String id) async {
    try {
      return await _repo.getBookingById(id);
    } catch (_) {
      return null;
    }
  }
}
