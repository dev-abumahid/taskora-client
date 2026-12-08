import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_conversation/get_conversation_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_messages/get_messages_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_receipent_info_by_conversationid/get_receipent_info_by_conversationid_response.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_conversation/post_conversation_response.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_message/post_message_request.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/chat_repository.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/conversation_viewmodel.dart';

// (MessagePaginationState kept intact if needed elsewhere, though not strictly bound to this viewmodel type)
class MessagePaginationState {
  final List<dynamic> messages;
  final int currentPage;
  final bool hasReachedMax;
  final bool isLoadingMore;

  const MessagePaginationState({
    required this.messages,
    required this.currentPage,
    required this.hasReachedMax,
    this.isLoadingMore = false,
  });

  MessagePaginationState copyWith({
    List<dynamic>? messages,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return MessagePaginationState(
      messages: messages ?? this.messages,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

final messagesViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<MessagesViewModel, List<Message>, String>(
      (conversationId) => MessagesViewModel(conversationId),
    );

final recipientInfoProvider = FutureProvider.autoDispose
    .family<GetReceipentInfoByConversationidResponse, String>((
      ref,
      conversationId,
    ) async {
      return ref
          .read(messagesViewModelProvider(conversationId).notifier)
          .getRecipientInfo();
    });

class MessagesViewModel extends AsyncNotifier<List<Message>> {
  final String conversationId;

  MessagesViewModel(this.conversationId);

  // 🟢 Local Pagination Tracking Variables
  int _currentPage = 1;
  final int _perPageLimit = AppConstants.defaultLimitSize;
  bool _hasReachedMax = false;
  bool _isLoadingMore = false;

  bool get isLoadingMore => _isLoadingMore;

  @override
  Future<List<Message>> build() async {
    // Reset local tracking states when building a new chat view context
    _currentPage = 1;
    _hasReachedMax = false;
    _isLoadingMore = false;

    final repo = ref.read(conversationRepositoryProvider);
    final res = await repo.fetchMessages(
      conversationID: conversationId,
      page: _currentPage,
      limit: _perPageLimit,
    );

    await markAsRead(conversationId);

    final items = res.data?.items;
    if (items == null) return <Message>[];

    final formattedList = List<Message>.from(items);
    if (formattedList.length < _perPageLimit) {
      _hasReachedMax = true;
    }

    return formattedList;
  }

  /// 🟢 Fetch Next Page when scrolling up near the boundary limit
  Future<void> fetchNextPage() async {
    if (_hasReachedMax || _isLoadingMore || state.isLoading) return;

    _isLoadingMore = true;
    final repo = ref.read(conversationRepositoryProvider);

    try {
      final nextPage = _currentPage + 1;
      final res = await repo.fetchMessages(
        conversationID: conversationId,
        page: nextPage,
        limit: _perPageLimit,
      );

      final items = res.data?.items ?? [];
      final newMessages = List<Message>.from(items);

      if (newMessages.isEmpty || newMessages.length < _perPageLimit) {
        _hasReachedMax = true;
      }

      final currentMessages = state.value ?? [];

      // Filter out duplicates if a message arrived via socket during load
      final filteredNewMessages = newMessages
          .where((nm) => !currentMessages.any((cm) => cm.id == nm.id))
          .toList();

      _currentPage = nextPage;
      // Append historic chunks to the end of the reversed list
      state = AsyncData([...currentMessages, ...filteredNewMessages]);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> markAsRead(String conversationId) async {
    final repo = ref.read(conversationRepositoryProvider);
    await repo.markMessageAsRead(conversationID: conversationId);

    ref
        .read(paginatedConversationProvider.notifier)
        .updateConversationItem(
          conversationId: conversationId,

          setUnreadCount: 0,
        );
  }

  Future<void> sendMessage({
    required String message,
    List<PostMessageAttachment>? attachments,
  }) async {
    final repo = ref.read(conversationRepositoryProvider);

    final res = await repo.sendMessage(
      conversationID: conversationId,
      message: message,
      attachments: attachments,
    );

    if (res.success && res.data != null) {
      final data = res.data!;

      final newMessage = Message(
        id: data.id,
        body: data.body,
        createdAt: DateTime.tryParse(data.createdAt) ?? DateTime.now(),
        senderId: data.senderId,
        senderName: data.senderName,
        senderAvatarUrl: data.senderAvatarUrl,
        isRead: data.isRead,
        attachments: data.attachments,
      );

      final current = state.value ?? [];

      if (!current.any((m) => m.id == newMessage.id)) {
        state = AsyncData([newMessage, ...current]);

        ref
            .read(conversationViewModelProvider.notifier)
            .updateConversationPreview(
              ConversationItem(
                id: conversationId,
                otherParticipant: OtherParticipant(
                  id: newMessage.senderId,
                  name: newMessage.senderName,
                  role: "user",
                ),
                unreadCount: 0,
                lastMessage: PostMessage(
                  body: newMessage.body,
                  createdAt: newMessage.createdAt,
                  isFromMe: true,
                ),
              ),
            );
      }
    }
  }

  Future<void> addIncomingMessage(Message message) async {
    final current = state.value ?? [];
    if (current.any((m) => m.id == message.id)) return;
    state = AsyncData([message, ...current]);
  }

  Future<void> refresh() async {
    _currentPage = 1;
    _hasReachedMax = false;
    _isLoadingMore = false;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(conversationRepositoryProvider);
      final res = await repo.fetchMessages(
        conversationID: conversationId,
        page: 1,
        limit: _perPageLimit,
      );
      final items = res.data?.items ?? [];
      if (items.length < _perPageLimit) {
        _hasReachedMax = true;
      }
      return List<Message>.from(items);
    });
  }

  Future<GetReceipentInfoByConversationidResponse> getRecipientInfo() async {
    final repo = ref.read(conversationRepositoryProvider);
    return repo.getRecipientInfoByConversationId(
      conversationId: conversationId,
    );
  }
}
