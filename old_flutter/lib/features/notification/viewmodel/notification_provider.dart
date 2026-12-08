import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/notification/model/notification_model.dart';

final notificationsProvider = FutureProvider<List<NotificationModel>>((
  ref,
) async {
  final response = await ApiClient.instance.get(AppEndpoints.notifications);

  // Response shape: { success, data: { items: [...], total, page, ... } }
  final body = response.data;
  List<dynamic> items = [];

  if (body is Map<String, dynamic>) {
    final data = body['data'];
    if (data is Map<String, dynamic>) {
      items = data['items'] as List<dynamic>? ?? [];
    } else if (data is List<dynamic>) {
      items = data;
    }
  } else if (body is List<dynamic>) {
    items = body;
  }

  return items
      .whereType<Map<String, dynamic>>()
      .map(NotificationModel.fromJson)
      .toList();
});
