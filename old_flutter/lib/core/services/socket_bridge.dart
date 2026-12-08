import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/services/socket_io_service.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/viewmodel/badge_provider.dart';

import 'package:service_marketplace_au_frontend/features/chat/model/get_messages/get_messages_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/active_conversation_provider.dart';

import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_active_conversation_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SocketBridge {
  SocketBridge._(this.ref, this.role);

  static SocketBridge? _instance;
  static bool _initialized = false;

  final Ref ref;
  final String role;

  static void initGlobal(Ref ref, String role) {
    if (_initialized) {
      if (_instance?.role != role) {
        dispose();
      } else {
        return;
      }
    }
    _instance = SocketBridge._(ref, role);
    _instance!._init();
    _initialized = true;
    debugPrint('[SocketBridge] Initialized for role: $role');
  }

  void _init() {
    // 🔔 1. UNIVERSAL LISTENERS: All Roles (Admin, Seeker, Provider)
    SocketIoService.instance.onNotificationBadge((data) {
      final Map<String, dynamic> jsonMap = Map<String, dynamic>.from(
        data as Map,
      );
      final count = jsonMap['count'] as int? ?? 0;

      ref.read(badgeProvider.notifier).setNotificationCount(count);
    });

    // 📩 Support Messages - Listened by everyone, handled conditionally by role
    SocketIoService.instance.onSupportMessageNew((data) {
      final Map<String, dynamic> jsonMap = Map<String, dynamic>.from(
        data as Map,
      );
      if (role == 'admin') {
        _handleAdminMessage(jsonMap, isWarningThread: false);
      } else if (role == 'seeker' || role == 'provider') {
        _handleMessage(jsonMap, category: ChatCategory.supportTicket);
      }
    });

    SocketIoService.instance.onWarningMessageNew((data) {
      final Map<String, dynamic> jsonMap = Map<String, dynamic>.from(
        data as Map,
      );
      if (role == 'admin') {
        _handleAdminMessage(jsonMap, isWarningThread: true);
      } else if (role == 'seeker' || role == 'provider') {
        _handleMessage(jsonMap, category: ChatCategory.warningThread);
      }
    });

    if (role == 'seeker' || role == 'provider') {
      SocketIoService.instance.onNewMessage((data) {
        final Map<String, dynamic> jsonMap = Map<String, dynamic>.from(
          data as Map,
        );
        _handleMessage(jsonMap, category: ChatCategory.normal);
      });

      SocketIoService.instance.onMessageBadge((data) {
        final Map<String, dynamic> jsonMap = Map<String, dynamic>.from(
          data as Map,
        );
        final count = jsonMap['count'] as int? ?? 0;
        ref.read(badgeProvider.notifier).setMessageCount(count);
      });
    }
  }

  /// Handles incoming pipeline data updates for standard chat (seekers/providers)
  void _handleMessage(Map<String, dynamic> message, {ChatCategory? category}) {
    final activeConversation = ref.read(activeConversationProvider);

    // 1. Determine the category - either explicitly passed or from active state
    final finalCategory = category ?? activeConversation?.category;
    if (finalCategory == null) return;

    // 2. Identify the correct ID based on category. We try to pull from the payload
    //    first so updates work even if the user isn't 'in' that specific chat screen.
    String? joinedId;
    switch (finalCategory) {
      case ChatCategory.normal:
        joinedId =
            (message['conversationId'] ?? message['conversationID']) as String?;
        joinedId ??= SocketIoService.instance.currentConversationId;
        break;
      case ChatCategory.supportTicket:
        joinedId = (message['ticketId'] ?? message['ticketID']) as String?;
        joinedId ??= SocketIoService.instance.currentTicketId;
        break;
      case ChatCategory.warningThread:
        joinedId =
            (message['warningThreadId'] ?? message['warningThreadID'])
                as String?;
        joinedId ??= SocketIoService.instance.currentWarningThreadId;
        break;
    }

    if (joinedId == null) return;

    final currentUserId = Supabase.instance.client.auth.currentUser?.id;
    if (currentUserId != null && message['senderId'] == currentUserId) {
      return;
    }

    ref
        .read(activeConversationProvider.notifier)
        .forwardIncoming(message, joinedId, category: finalCategory);
  }

  /// Handles incoming pipeline data updates for support and warnings (Admin perspective)
  void _handleAdminMessage(
    Map<String, dynamic> message, {
    required bool isWarningThread,
  }) {
    final activeAdminChat = ref.read(adminActiveConversationProvider);
    if (activeAdminChat == null) return;

    final String contextRoomId = isWarningThread
        ? (SocketIoService.instance.currentWarningThreadId ?? '')
        : (SocketIoService.instance.currentTicketId ?? '');

    if (activeAdminChat.id != contextRoomId) return;
    ref
        .read(adminActiveConversationProvider.notifier)
        .forwardIncoming(message, isWarningThread);
  }

  static void dispose() {
    if (!_initialized) return;
    debugPrint('[SocketBridge] Disposing active event hooks...');
    SocketIoService.instance.clearAllListeners();
    _initialized = false;
    _instance = null;
  }
}
