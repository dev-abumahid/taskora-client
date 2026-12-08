import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_warning_threads_message/get_warning_threads_message_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_warning_threads_message/get_warning_threads_message_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_warning_threads_message/post_warning_threads_message_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_warning_threads_message/post_warning_threads_message_response.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_response.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_chat_repository.dart';

// Using NotifierProvider here allows your class to extend AsyncNotifier safely
// while keeping your exact constructor injection strategy intact.
final adminWarningMessagesViewModelProvider =
    AsyncNotifierProvider.family<
      AdminWarningMessagesViewModel,
      List<WarningThreadMessageItem>,
      ({bool isWarningThread, String id})
    >(
      (params) =>
          AdminWarningMessagesViewModel(params.isWarningThread, params.id),
    );

class AdminWarningMessagesViewModel
    extends AsyncNotifier<List<WarningThreadMessageItem>> {
  final bool isWarningThread;
  final String id;

  AdminWarningMessagesViewModel(this.isWarningThread, this.id);

  @override
  Future<List<WarningThreadMessageItem>> build() async {
    final repo = ref.read(adminConversationRepositoryProvider);

    final dynamic res = await repo.fetchWarningThreadMessages(
      GetWarningThreadsMessageRequestModel(id: id),
    );

    final dynamic container = res.data;

    if (container is GetWarningThreadsMessageResponseData) {
      return container.items;
    }

    // Safety fallback parser mapping
    final List<dynamic> rawItems = container?.items ?? [];
    return rawItems.map((item) {
      if (item is WarningThreadMessageItem) return item;
      return WarningThreadMessageItem.fromJson(item as Map<String, dynamic>);
    }).toList();
  }

  Future<void> adminSendMessage({
    required String body,
    List<String>? attachments,
  }) async {
    final repo = ref.read(adminConversationRepositoryProvider);

    final dynamic res = await repo.sendWarningThreadMessage(
      PostWarningThreadsMessageRequestModel(
        id: id,
        body: body,
        attachments: attachments,
      ),
    );

    final responseData = (res as PostWarningThreadsMessageResponse).data;

    if (responseData != null) {
      final newMessage = WarningThreadMessageItem(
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

  Future<void> addIncomingMessage(WarningThreadMessageItem message) async {
    final current = state.value ?? [];
    if (current.any((m) => m.id == message.id)) return;
    state = AsyncData([message, ...current]);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => build());
  }

  // ✅ Fetch admin recipient info for a warning thread conversation
  Future<GetAdminReceipentInfoByConversationidResponse>
  getAdminReceipentInfoByConversationId() async {
    final repo = ref.read(adminConversationRepositoryProvider);

    return repo.getAdminReceipentInfoByConversationIdFromWarningThread(
      request: GetAdminReceipentInfoByConversationidRequest(conversationID: id),
    );
  }
}
