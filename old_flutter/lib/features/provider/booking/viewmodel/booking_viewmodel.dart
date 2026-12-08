import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/model/booking_detail.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/model/booking_list_item.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/viewmodel/booking_repository.dart';

final bookingViewModelProvider =
    AsyncNotifierProvider<BookingViewModel, List<BookingListItem>>(
      BookingViewModel.new,
    );

/// A family provider that triggers a status-based fetch in the shared [BookingViewModel].
/// Pagination remains centralized in [BookingViewModel].
final bookingsByStatusProvider = FutureProvider.family
    .autoDispose<List<BookingListItem>, String?>((ref, status) {
      return ref
          .read(bookingViewModelProvider.notifier)
          .getBookings(status: status);
    });

final bookingLoadingMoreProvider = StateProvider<bool>((ref) => false);

class BookingViewModel extends AsyncNotifier<List<BookingListItem>> {
  BookingRepository get _repo => ref.read(bookingRepositoryProvider);

  int _page = 1;
  bool _hasMore = true;
  String? _currentStatus;
  static const int _limit = AppConstants.defaultLimitSize;

  bool get hasMore => _hasMore;
  String? get currentStatus => _currentStatus;

  @override
  Future<List<BookingListItem>> build() async {
    return await getBookings();
  }

  /// Fetch first page of bookings (optional status filter). Mutates state and resets pagination.
  /// Returns the list to maintain compatibility with web dependencies.
  Future<List<BookingListItem>> getBookings({String? status}) async {
    _currentStatus = status;
    _page = 1;
    _hasMore = true;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final items = await _repo.getBookings(
        status: _currentStatus,
        page: _page,
        limit: _limit,
      );
      _hasMore = items.length >= _limit;
      return items;
    });

    return state.value ?? [];
  }

  /// Load More Bookings. Appends to existing state.
  Future<void> loadMoreBookings() async {
    if (ref.read(bookingLoadingMoreProvider) || !_hasMore || state.isLoading) {
      return;
    }

    ref.read(bookingLoadingMoreProvider.notifier).state = true;

    try {
      final nextPage = _page + 1;
      final newItems = await _repo.getBookings(
        status: _currentStatus,
        page: nextPage,
        limit: _limit,
      );

      _page = nextPage;
      _hasMore = newItems.length >= _limit;

      final currentItems = state.value ?? [];
      state = AsyncData([...currentItems, ...newItems]);
    } catch (e, st) {
      // Keep existing data on error
    } finally {
      ref.read(bookingLoadingMoreProvider.notifier).state = false;
    }
  }

  /// Fetch a single booking by id. Does NOT mutate list state.
  Future<BookingDetail?> getBookingDetail(String id) async {
    try {
      return await _repo.getBookingById(id);
    } catch (_) {
      return null;
    }
  }

  /// Approve: sets status to 'selected'.
  Future<bool> approveBooking(String id) async {
    state = const AsyncLoading();
    try {
      await _repo.updateBookingStatus(id, 'selected');
      // After action, refresh the current list to reflect status changes
      await getBookings(status: _currentStatus);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }

  /// Reject: sets status to 'rejected'.
  Future<bool> rejectBooking(String id) async {
    state = const AsyncLoading();
    try {
      await _repo.updateBookingStatus(id, 'rejected');
      // After action, refresh the current list to reflect status changes
      await getBookings(status: _currentStatus);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }
}
