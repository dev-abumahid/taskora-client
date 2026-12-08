import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/model/get_message_count/get_message_count_response_model.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/model/get_notification_count/get_notification_count_response_model.dart';

final badgeRepositoryProvider = Provider<BadgeRepository>(
  (ref) => BadgeRepository(),
);

class BadgeRepository {
  Future<GetNotificationCountResponseModel> getNotificationUnreadCount() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.notificationsUnreadCount,
      );
      return GetNotificationCountResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<GetMessageCountResponseModel> getConversationUnreadCount() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.conversationsUnreadCount,
      );
      return GetMessageCountResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      rethrow;
    }
  }
}
