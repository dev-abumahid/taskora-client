import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/notification/model/get_notifications/get_notifications_response.dart';
import 'package:service_marketplace_au_frontend/features/notification/model/post_fcm_token/post_fcm_token_request.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(),
);

class NotificationRepository {
  Future<NotificationsResponse> fetchNotifications({
    int page = 1,
    int limit = AppConstants.defaultLimitSize,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.notifications,
        queryParameters: {'page': page, 'limit': limit},
      );

      debugPrint('Fetch Notifications Success: ${response.data}');

      return NotificationsResponse.fromJson(response.data);
    } catch (e) {
      debugPrint('Repository Error (fetchNotifications): $e');
      rethrow;
    }
  }

  Future<void> registerFcmToken({required String token}) async {
    try {
      final request = PostFcmTokenRequest(token: token, platform: "web");

      await ApiClient.instance.post(
        AppEndpoints.notificationFcmToken,
        data: request.toJson(),
      );

      debugPrint('Register FCM Token Success');
    } catch (e) {
      debugPrint('Repository Error (registerFcmToken): $e');
      rethrow;
    }
  }

  Future<void> removeFcmToken({required String token}) async {
    try {
      await ApiClient.instance.delete(
        AppEndpoints.notificationFcmTokenDelete.replaceAll('{token}', token),
      );

      debugPrint('Remove FCM Token Success');
    } catch (e) {
      debugPrint('Repository Error (removeFcmToken): $e');
      rethrow;
    }
  }

  Future<void> markNotificationAsRead({required String notificationID}) async {
    try {
      await ApiClient.instance.patch(
        AppEndpoints.notificationRead.replaceAll('{id}', notificationID),
      );

      debugPrint('Mark Notification As Read Success: $notificationID');
    } catch (e) {
      debugPrint('Repository Error (markNotificationAsRead): $e');
      rethrow;
    }
  }

  Future<void> markAllNotificationsAsRead() async {
    try {
      await ApiClient.instance.patch(AppEndpoints.notificationsReadAll);

      debugPrint('Mark All Notifications As Read Success');
    } catch (e) {
      debugPrint('Repository Error (markAllNotificationsAsRead): $e');
      rethrow;
    }
  }
}
