import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/seeker/booking/model/seeker_booking_detail.dart';
import 'package:service_marketplace_au_frontend/features/seeker/booking/model/seeker_booking_list_item.dart';

final seekerBookingRepositoryProvider = Provider<SeekerBookingRepository>((
  ref,
) {
  return SeekerBookingRepository();
});

class SeekerBookingRepository {
  Future<({List<SeekerBookingListItem> items, int total})> getBookings({
    required int page,
    required int limit,
    String? status,
  }) async {
    final Map<String, dynamic> query = {'page': page, 'limit': limit};
    if (status != null && status != 'all') {
      query['status'] = status;
    }

    final response = await ApiClient.instance.get(
      AppEndpoints.seekerBookingsList,
      queryParameters: query,
    );

    final data = response.data['data'];
    final itemsList = data['items'] as List;
    final total = data['total'] as int? ?? 0;

    final items = itemsList
        .map((e) => SeekerBookingListItem.fromJson(e as Map<String, dynamic>))
        .toList();

    return (items: items, total: total);
  }

  Future<SeekerBookingDetail> getBookingById(String id) async {
    final response = await ApiClient.instance.get(
      AppEndpoints.seekerBookingById.replaceFirst('{id}', id),
    );

    return SeekerBookingDetail.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }
}
