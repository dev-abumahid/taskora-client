import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/conversation_model.dart';

final conversationsProvider = FutureProvider<List<ConversationModel>>((
  ref,
) async {
  final response = await ApiClient.instance.get(AppEndpoints.conversations);

  final body = response.data;
  List<dynamic> items = [];

  if (body is Map<String, dynamic>) {
    // Shape: { items: [...], total, page, ... }
    items = body['items'] as List<dynamic>? ?? [];
  } else if (body is List<dynamic>) {
    items = body;
  }

  return items
      .whereType<Map<String, dynamic>>()
      .map(ConversationModel.fromJson)
      .toList();
});
