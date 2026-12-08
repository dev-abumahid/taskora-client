import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/admin/notification/model/get_bid_notifications/get_bid_notifications_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/notification/model/get_bid_notifications/get_bid_notifications_response.dart';

final adminBidNotificationRepositoryProvider =
    Provider<AdminBidNotificationRepository>(
      (ref) => AdminBidNotificationRepository(),
    );

class AdminBidNotificationRepository {
  Future<GetBidNotificationsResponse> fetchBidNotifications({
    required GetBidNotificationsRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.adminBidNotifications,
        queryParameters: request.toQueryParams(),
      );

      debugPrint('Fetch Bid Notifications Success: ${response.data}');

      return GetBidNotificationsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchBidNotifications): $e');
      rethrow;
    }
  }
}
