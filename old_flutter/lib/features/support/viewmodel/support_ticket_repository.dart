import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/support/model/post_support_ticket/post_support_ticket_request.dart';
import 'package:service_marketplace_au_frontend/features/support/model/post_support_ticket/post_support_ticket_response.dart';

final supportTicketRepositoryProvider = Provider<SupportTicketRepository>(
  (ref) => SupportTicketRepository(),
);

class SupportTicketRepository {
  Future<PostSupportTicketResponse> submitTicket({
    required PostSupportTicketRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.submitSupportTicket,
        data: request.toBodyJson(),
      );

      debugPrint('Submit Support Ticket Success: ${response.data}');

      return PostSupportTicketResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (submitSupportTicket): $e');
      rethrow;
    }
  }
}
