import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_response.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_support_tickets_message/get_support_tickets_message_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_support_tickets_message/get_support_tickets_message_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_support_tickets_message/post_support_tickets_message_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_support_tickets_message/post_support_tickets_message_response.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_chat_repository.dart';

// Using NotifierProvider here allows your class to extend AsyncNotifier safely
// while keeping your exact constructor injection strategy intact.
final adminSupportTicketsViewModelProvider =
    AsyncNotifierProvider.family<
      AdminSupportMessagesViewModel,
      List<SupportTicketMessageItem>,
      ({bool isWarningThread, String id})
    >(
      (params) =>
          AdminSupportMessagesViewModel(params.isWarningThread, params.id),
    );

class AdminSupportMessagesViewModel
    extends AsyncNotifier<List<SupportTicketMessageItem>> {
  final bool isWarningThread;
  final String id;

  AdminSupportMessagesViewModel(this.isWarningThread, this.id);

  @override
  Future<List<SupportTicketMessageItem>> build() async {
    final repo = ref.read(adminConversationRepositoryProvider);

    final dynamic res = await repo.fetchSupportTicketMessages(
      GetSupportTicketsMessageRequestModel(id: id),
    );

    final dynamic container = res.data;

    if (container is GetSupportTicketMessagesResponseData) {
      return container.items;
    }

    // Safety fallback parser mapping
    final List<dynamic> rawItems = container?.items ?? [];
    return rawItems.map((item) {
      if (item is SupportTicketMessageItem) return item;
      return SupportTicketMessageItem.fromJson(item as Map<String, dynamic>);
    }).toList();
  }

  Future<void> adminSendMessage({
    required String body,
    List<String>? attachments,
  }) async {
    final repo = ref.read(adminConversationRepositoryProvider);

    final dynamic res = await repo.sendSupportTicketMessage(
      PostSupportTicketsMessageRequestModel(
        id: id,
        body: body,
        attachments: attachments,
      ),
    );

    final responseData = (res as PostSupportTicketsMessageResponse).data;

    if (responseData != null) {
      final newMessage = SupportTicketMessageItem(
        id: responseData.id,
        body: responseData.body,
        senderType: 'admin',
        senderName: responseData.senderName,
        senderAvatarUrl: responseData.senderAvatarUrl,
        attachments: responseData.attachments,
        createdAt: DateTime.tryParse(responseData.createdAt) ?? DateTime.now(),
      );

      final current = state.value ?? [];
      if (!current.any((m) => m.id == newMessage.id)) {
        state = AsyncData([newMessage, ...current]);
      }
    }
  }

  Future<void> addIncomingMessage(SupportTicketMessageItem message) async {
    final current = state.value ?? [];
    if (current.any((m) => m.id == message.id)) return;
    state = AsyncData([message, ...current]);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => build());
  }

  // ✅ Fetch admin recipient info for a warning thread conversation
  //  FIXED METHOD FOR AdminSupportMessagesViewModel
  Future<GetAdminReceipentInfoByConversationidResponse>
  getAdminReceipentInfoByConversationId() async {
    final repo = ref.read(adminConversationRepositoryProvider);

    // Point this to your support-specific repository helper method!
    return repo.getAdminReceipentInfoByConversationIdFromSupportTicket(
      request: GetAdminReceipentInfoByConversationidRequest(conversationID: id),
    );
  }
}
