import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class SocketIoService {
  String? _currentConversationId;
  String? _currentTicketId;
  String? _currentWarningThreadId;

  SocketIoService._();
  static final SocketIoService instance = SocketIoService._();

  String? get currentConversationId => _currentConversationId;
  String? get currentTicketId => _currentTicketId;
  String? get currentWarningThreadId => _currentWarningThreadId;

  // 🛠️ Callback storage to survive socket disposals/reconnects
  void Function(dynamic)? _onNewMessageCallback;
  void Function(dynamic)? _onSupportMessageCallback;
  void Function(dynamic)? _onWarningMessageCallback;
  void Function(dynamic)? _onMessageBadgeCallback;
  void Function(dynamic)? _onNotificationBadgeCallback;

  io.Socket? _socket;
  io.Socket? get socket => _socket;
  bool get isConnected => _socket?.connected ?? false;

  void connect(String token) {
    // If a previous socket exists but is no longer alive, tear it down before
    // building a new one. Without this, a token refresh (or any other path
    // that re-calls connect() after a network blip) leaks the old socket's
    // event listeners and leaves _current*Id pointing at rooms the new
    // connection has not joined.
    if (_socket != null && _socket!.connected == false) {
      print('SocketIoService: Disposing stale socket before reconnect...');
      _socket!.dispose();
      _socket = null;
    }

    if (_socket?.connected == true) {
      print('SocketIoService: Already connected.');
      return;
    }

    _socket = io.io(
      AppConstants.socketIoBaseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setPath('/app/socket.io')
          .setAuth({'token': token})
          .enableForceNew()
          .enableReconnection()
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(5000)
          .disableAutoConnect()
          .build(),
    );

    _socket?.onConnect((_) {
      print('SocketIoService: [EVENT] Connected Successfully');
      // The manager re-emits `connect` after any auto-reconnect, but our
      // application-level `join-*` events are NOT replayed by the server —
      // they have to be re-sent by the client on every (re)connect, otherwise
      // the user is silently dropped from every room and stops receiving
      // real-time messages until they navigate away and back.
      _rejoinAllRooms();
      _attachListeners(); // 🟢 Re-attach all hooks
    });
    _socket?.onConnectError(
      (data) => print('SocketIoService: [EVENT] Connection Error: $data'),
    );
    _socket?.onDisconnect(
      (data) => print('SocketIoService: [EVENT] Disconnected: $data'),
    );
    _socket?.onError(
      (data) => print('SocketIoService: [EVENT] General Error: $data'),
    );

    _socket?.connect();
  }

  /// Internal helper to re-attach all registered listeners whenever a new
  /// socket instance is created or a reconnection happens.
  void _attachListeners() {
    final s = _socket;
    if (s == null) return;

    if (_onNewMessageCallback != null) {
      s.off('conversation.message.new');
      s.on('conversation.message.new', (value) {
        print("SocketIoService: newMessage callback triggered $value");
        _onNewMessageCallback!(value);
      });
    }
    if (_onSupportMessageCallback != null) {
      s.off('support-message.new');
      s.on('support-message.new', _onSupportMessageCallback!);
    }
    if (_onWarningMessageCallback != null) {
      s.off('warning-message.new');
      s.on('warning-message.new', _onWarningMessageCallback!);
    }
    if (_onMessageBadgeCallback != null) {
      s.off('message.badge');
      s.on('message.badge', _onMessageBadgeCallback!);
    }
    if (_onNotificationBadgeCallback != null) {
      s.off('notification.badge');
      s.on('notification.badge', _onNotificationBadgeCallback!);
    }
  }

  /// Re-emit every active `join-*` event for the rooms the service still
  /// believes the user is in. Called from the socket's onConnect handler so
  /// that initial connect and any manager-driven reconnect both re-subscribe.
  void _rejoinAllRooms() {
    final socket = _socket;
    if (socket == null) return;

    if (_currentConversationId != null) {
      print('SocketIoService: re-join-conversation $_currentConversationId');
      socket.emit('join-conversation', _currentConversationId);
    }
    if (_currentTicketId != null) {
      print('SocketIoService: re-join-support-ticket $_currentTicketId');
      socket.emit('join-support-ticket', _currentTicketId);
    }
    if (_currentWarningThreadId != null) {
      print('SocketIoService: re-join-warning-thread $_currentWarningThreadId');
      socket.emit('join-warning-thread', _currentWarningThreadId);
    }
  }

  void disconnect() {
    print('SocketIoService: Disposing socket...');
    _currentConversationId = null;
    _currentTicketId = null;
    _currentWarningThreadId = null;
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  // 💬 Standard Chat Rooms
  void joinConversation(String conversationId) {
    _joinRoom(conversationId: conversationId);
  }

  // 🛠️ Admin Support Ticket Rooms
  void joinSupportTicket(String ticketId) {
    _joinRoom(ticketId: ticketId);
  }

  void leaveSupportTicket(String ticketId) {
    if (_currentTicketId == ticketId) _currentTicketId = null;
    _socket?.emit('leave-support-ticket', ticketId);
    _socket?.off('support-message.new');
  }

  // 🛠️ Admin Warning Thread Rooms
  void joinWarningThread(String threadId) {
    _joinRoom(warningThreadId: threadId);
  }

  /// Updates the matching `_current*` field and emits the right `join-*`
  /// event. Centralised so the three public join methods stay symmetric and
  /// the buffer-and-emit logic lives in one place.
  void _joinRoom({
    String? conversationId,
    String? ticketId,
    String? warningThreadId,
  }) {
    final socket = _socket;
    if (conversationId != null) {
      _currentConversationId = conversationId;
      print("SocketIoService: join-conversation $conversationId");
      socket?.emit('join-conversation', conversationId);
    } else if (ticketId != null) {
      _currentTicketId = ticketId;
      print("SocketIoService: join-support-ticket $ticketId");
      socket?.emit('join-support-ticket', ticketId);
    } else if (warningThreadId != null) {
      _currentWarningThreadId = warningThreadId;
      print("SocketIoService: join-warning-thread $warningThreadId");
      socket?.emit('join-warning-thread', warningThreadId);
    }
  }

  void leaveWarningThread(String threadId) {
    if (_currentWarningThreadId == threadId) _currentWarningThreadId = null;
    _socket?.emit('leave-warning-thread', threadId);
    _socket?.off('warning-message.new');
  }

  // 🔔 Event Streams Registration Hooks
  void onNewMessage(void Function(dynamic data) callback) {
    print("SocketIoService: registering newMessage callback");
    _onNewMessageCallback = callback;
    _socket?.off('conversation.message.new');

    // Pass the actual callback directly into the socket listener
    _socket?.on('conversation.message.new', (value) {
      print("SocketIoService: newMessage callback triggered $value");
      callback(value);
    });
  }

  void onSupportMessageNew(void Function(dynamic data) callback) {
    print("SocketIoService: registering newSupportMessage callback");
    _onSupportMessageCallback = callback;
    _socket?.off('support-message.new');
    _socket?.on('support-message.new', callback);
  }

  void onWarningMessageNew(void Function(dynamic data) callback) {
    print("SocketIoService: registering onWarningMessageNew callback");
    _onWarningMessageCallback = callback;
    _socket?.off('warning-message.new');
    _socket?.on('warning-message.new', callback);
  }

  void onMessageBadge(void Function(dynamic data) callback) {
    _onMessageBadgeCallback = callback;
    _socket?.off('message.badge');
    _socket?.on('message.badge', callback);
  }

  void onNotificationBadge(void Function(dynamic data) callback) {
    _onNotificationBadgeCallback = callback;
    _socket?.off('notification.badge');
    _socket?.on('notification.badge', callback);
  }

  void clearAllListeners() {
    _onNewMessageCallback = null;
    _onSupportMessageCallback = null;
    _onWarningMessageCallback = null;
    _onMessageBadgeCallback = null;
    _onNotificationBadgeCallback = null;

    _socket?.off('conversation.message.new');
    _socket?.off('support-message.new');
    _socket?.off('warning-message.new');
    _socket?.off('message.badge');
    _socket?.off('notification.badge');
    print('SocketIoService: All stream hooks unbound.');
  }
}
