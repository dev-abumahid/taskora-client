import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/services/socket_io_service.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_support_tickets/get_all_support_tickets_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_support_tickets_message/get_support_tickets_message_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_warning_threads_message/get_warning_threads_message_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_all_warning_threads/get_all_warning_threads_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_conversation/get_conversation_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_messages/get_messages_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_conversation/post_conversation_response.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/message_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/conversation_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/wt_message_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/st_message_viewmodel.dart';

enum ChatCategory { normal, warningThread, supportTicket }

class ActiveChatState {
  final String id;
  final ChatCategory category;

  const ActiveChatState({required this.id, required this.category});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActiveChatState && other.id == id && other.category == category;

  @override
  int get hashCode => id.hashCode ^ category.hashCode;
}

final activeConversationProvider =
    NotifierProvider<ActiveConversationNotifier, ActiveChatState?>(
      ActiveConversationNotifier.new,
    );

class ActiveConversationNotifier extends Notifier<ActiveChatState?> {
  @override
  ActiveChatState? build() => null;

  /// Sets the active conversation for the user, gracefully cleanup old socket channels
  void setActive(String? id, {required ChatCategory category}) {
    final previousState = state;

    if (id == null) {
      _leaveChannel(previousState);
      state = null;
      return;
    }

    state = ActiveChatState(id: id, category: category);

    // 1. If transitioning away from an active distinct room, clean up sockets
    if (previousState != null &&
        (previousState.id != id || previousState.category != category)) {
      _leaveChannel(previousState);
    }

    // 2. Join the new respective real-time stream channel
    switch (category) {
      case ChatCategory.normal:
        SocketIoService.instance.joinConversation(id);
        break;
      case ChatCategory.warningThread:
        SocketIoService.instance.joinWarningThread(id);
        // Add user-side markAsRead for warnings here if needed
        break;
      case ChatCategory.supportTicket:
        SocketIoService.instance.joinSupportTicket(id);
        // Add user-side markAsRead for support here if needed
        break;
    }
  }

  void forwardIncoming(
    Map<String, dynamic> messageJson,
    String joinedConversationId, {
    required ChatCategory category,
  }) {
    final currentActive = state;
    final conversationVM = ref.read(conversationViewModelProvider.notifier);

    final isVisible =
        currentActive != null &&
        currentActive.id == joinedConversationId &&
        currentActive.category == category;

    // 1. Parse and route preview updates to conversationViewModelProvider
    dynamic parsedMessage;
    switch (category) {
      case ChatCategory.normal:
        final msg = Message.fromJson(messageJson);
        parsedMessage = msg;

        conversationVM.updateConversationPreview(
          ConversationItem(
            id: joinedConversationId,
            otherParticipant: OtherParticipant(
              id: msg.senderId,
              name: msg.senderName,
              role: "user",
            ),
            unreadCount: isVisible ? 0 : 1,
            lastMessage: PostMessage(
              body: msg.body,
              createdAt: msg.createdAt,
              isFromMe: false,
            ),
          ),
          incrementUnread: !isVisible,
        );
        break;

      case ChatCategory.warningThread:
        final msg = WarningThreadMessageItem.fromJson(messageJson);
        parsedMessage = msg;

        conversationVM.updateWarningThreadItemPreview(
          WarningThreadItem(
            id: joinedConversationId,
            reportRef: '',
            suspensionDeadline: DateTime.now(),
            recipientName: msg.senderName,
            createdAt: msg.createdAt,
            isClosed: false,
            lastMessageBody: msg.body,
            lastMessageAt: msg.createdAt,
          ),
          incrementUnread: !isVisible,
        );
        break;

      case ChatCategory.supportTicket:
        final msg = SupportTicketMessageItem.fromJson(messageJson);
        parsedMessage = msg;

        conversationVM.updateSupportTicketItemPreview(
          SupportTicketItem(
            id: joinedConversationId,
            subject: '',
            senderName: msg.senderName,
            createdAt: msg.createdAt,
            lastMessageSenderType: msg.senderType,
            lastMessageBody: msg.body,
            lastMessageAt: msg.createdAt,
            unreadCount: isVisible ? 0 : 1,
          ),
          incrementUnread: !isVisible,
        );
        break;
    }
    if (isVisible) {
      switch (category) {
        case ChatCategory.normal:
          ref
              .read(messagesViewModelProvider(joinedConversationId).notifier)
              .addIncomingMessage(parsedMessage as Message);
          break;

        case ChatCategory.warningThread:
          ref
              .read(
                warningMessagesViewModelProvider((
                  isWarningThread: true,
                  id: joinedConversationId,
                )).notifier,
              )
              .addIncomingMessage(parsedMessage as WarningThreadMessageItem);
          break;

        case ChatCategory.supportTicket:
          ref
              .read(
                supportTicketsViewModelProvider((
                  isWarningThread: false,
                  id: joinedConversationId,
                )).notifier,
              )
              .addIncomingMessage(parsedMessage as SupportTicketMessageItem);
          break;
      }
    }
  }

  /// Internal helper to leave correct channels gracefully
  void _leaveChannel(ActiveChatState? chatState) {
    if (chatState == null) return;

    switch (chatState.category) {
      case ChatCategory.normal:
        SocketIoService.instance.socket?.emit(
          'leave-conversation',
          chatState.id,
        );
        break;
      case ChatCategory.warningThread:
        SocketIoService.instance.socket?.emit(
          'leave-warning-thread',
          chatState.id,
        );
        break;
      case ChatCategory.supportTicket:
        SocketIoService.instance.socket?.emit(
          'leave-support-ticket',
          chatState.id,
        );
        break;
    }
  }
}
