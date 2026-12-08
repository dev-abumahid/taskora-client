import 'package:flutter_riverpod/flutter_riverpod.dart';

// Explicitly import both sub-feature models and their specialized providers
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_warning_threads_message/get_warning_threads_message_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_support_tickets_message/get_support_tickets_message_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_st_message_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_wt_message_viewmodel.dart';

final adminActiveConversationProvider =
    NotifierProvider<
      ActiveConversationNotifier,
      ({String id, bool isWarningThread})?
    >(ActiveConversationNotifier.new);

class ActiveConversationNotifier
    extends Notifier<({String id, bool isWarningThread})?> {
  @override
  ({String id, bool isWarningThread})? build() => null;

  void setActive(String? id, {required bool isWarningThread}) {
    if (id == null) {
      state = null;
    } else {
      state = (id: id, isWarningThread: isWarningThread);
    }
  }

  void forwardIncoming(Map<String, dynamic> message, bool isWarningThread) {
    final active = state;
    if (active == null) return;

    if (isWarningThread) {
      final warningMessage = WarningThreadMessageItem.fromJson(message);
      ref
          .read(
            adminWarningMessagesViewModelProvider((
              isWarningThread: true,
              id: active.id,
            )).notifier,
          )
          .addIncomingMessage(warningMessage);
    } else {
      final supportMessage = SupportTicketMessageItem.fromJson(message);

      ref
          .read(
            adminSupportTicketsViewModelProvider((
              isWarningThread: false,
              id: active.id,
            )).notifier,
          )
          .addIncomingMessage(supportMessage);
    }
  }
}
