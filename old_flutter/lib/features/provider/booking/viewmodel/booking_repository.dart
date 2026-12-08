import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/model/booking_detail.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/model/booking_list_item.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => BookingRepository(),
);

class BookingRepository {
  /// GET /api/bookings?status=...&page=...&limit=...
  Future<List<BookingListItem>> getBookings({
    String? status,
    int page = 1,
    int limit = AppConstants.defaultLimitSize,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (status != null && status.isNotEmpty) params['status'] = status;

    final response = await ApiClient.instance.get(
      AppEndpoints.providerBookingsList,
      queryParameters: params,
    );

    final body = response.data;
    List<dynamic> items;
    if (body is List) {
      items = body;
    } else if (body is Map<String, dynamic>) {
      // Handle { data: { items: [...] } } wrapper returned by the API
      final data = body['data'];
      if (data is Map<String, dynamic>) {
        items = data['items'] as List? ?? data['bookings'] as List? ?? [];
      } else if (data is List) {
        items = data;
      } else {
        items = body['items'] as List? ?? body['bookings'] as List? ?? [];
      }
    } else {
      items = [];
    }
    return items
        .map((e) => BookingListItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /api/bookings/{id}
  Future<BookingDetail> getBookingById(String id) async {
    final endpoint = AppEndpoints.providerBookingById.replaceFirst('{id}', id);
    final response = await ApiClient.instance.get(endpoint);
    final body = response.data as Map<String, dynamic>;
    // Unwrap { success, data: {...} } envelope
    final json = body['data'] is Map<String, dynamic>
        ? body['data'] as Map<String, dynamic>
        : body;
    return BookingDetail.fromJson(json);
  }

  /// PATCH /api/bookings/{id}/status
  Future<void> updateBookingStatus(String id, String status) async {
    final endpoint = AppEndpoints.providerBookingUpdateStatus.replaceFirst(
      '{id}',
      id,
    );
    try {
      await ApiClient.instance.patch(endpoint, data: {'status': status});
    } catch (e) {
      debugPrint('BookingRepository.updateBookingStatus error: $e');
      rethrow;
    }
  }
}
