import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_warning_threads_message/get_warning_threads_message_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_warning_threads_message/get_warning_threads_message_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_warning_threads_message/post_warning_threads_message_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_warning_threads_message/post_warning_threads_message_response.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_response.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_all_warning_threads/get_all_warning_threads_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/chat_repository.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/conversation_viewmodel.dart';

final warningMessagesViewModelProvider =
    AsyncNotifierProvider.family<
      WarningMessagesViewModel,
      List<WarningThreadMessageItem>,
      ({bool isWarningThread, String id})
    >((params) => WarningMessagesViewModel(params.isWarningThread, params.id));

class WarningMessagesViewModel
    extends AsyncNotifier<List<WarningThreadMessageItem>> {
  final bool isWarningThread;
  final String id;

  WarningMessagesViewModel(this.isWarningThread, this.id);

  // 🟢 Local Pagination Tracking Variables
  int _currentPage = 1;
  final int _perPageLimit = AppConstants.defaultLimitSize;
  bool _hasReachedMax = false;
  bool _isLoadingMore = false;

  bool get isLoadingMore => _isLoadingMore;

  @override
  Future<List<WarningThreadMessageItem>> build() async {
    _currentPage = 1;
    _hasReachedMax = false;
    _isLoadingMore = false;

    return _fetchPage(page: _currentPage);
  }

  /// Helper task to query specific page pages from repository layers cleanly
  Future<List<WarningThreadMessageItem>> _fetchPage({required int page}) async {
    final repo = ref.read(conversationRepositoryProvider);

    // Adjusted request to accept pagination parameters if supported by the model/endpoint
    final dynamic res = await repo.fetchWarningThreadMessages(
      GetWarningThreadsMessageRequestModel(
        id: id,
        page: page,
        limit: _perPageLimit,
      ),
    );

    final dynamic container = res.data;
    List<WarningThreadMessageItem> parsedItems = [];

    if (container is GetWarningThreadsMessageResponseData) {
      parsedItems = container.items;
    } else {
      final List<dynamic> rawItems = container?.items ?? [];
      parsedItems = rawItems.map((item) {
        if (item is WarningThreadMessageItem) return item;
        return WarningThreadMessageItem.fromJson(item as Map<String, dynamic>);
      }).toList();
    }

    if (parsedItems.length < _perPageLimit) {
      _hasReachedMax = true;
    }

    return parsedItems;
  }

  /// 🟢 Fetch Next Page when scrolling up near the layout limit
  Future<void> fetchNextPage() async {
    if (_hasReachedMax || _isLoadingMore || state.isLoading) return;

    _isLoadingMore = true;

    try {
      final nextPage = _currentPage + 1;
      final newMessages = await _fetchPage(page: nextPage);

      final currentMessages = state.value ?? [];

      // Prevent duplicate appends if live sockets fired early
      final filteredNewMessages = newMessages
          .where((nm) => !currentMessages.any((cm) => cm.id == nm.id))
          .toList();

      _currentPage = nextPage;
      state = AsyncData([...currentMessages, ...filteredNewMessages]);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> sendMessage({
    required String body,
    List<String>? attachments,
  }) async {
    final repo = ref.read(conversationRepositoryProvider);

    final dynamic res = await repo.sendWarningThreadMessage(
      PostWarningThreadsMessageRequestModel(
        id: id, // Assuming 'id' is the warning thread/conversation ID
        body: body,
        attachments: attachments,
      ),
    );

    final responseData = (res as PostWarningThreadsMessageResponse).data;

    if (responseData != null) {
      final newMessage = WarningThreadMessageItem(
        id: responseData.id,
        body: responseData.body,
        senderType: 'user',
        senderName: responseData.senderName,
        senderAvatarUrl: responseData.senderAvatarUrl,
        attachments: responseData.attachments,
        createdAt: DateTime.tryParse(responseData.createdAt) ?? DateTime.now(),
      );

      final current = state.value ?? [];
      if (!current.any((m) => m.id == newMessage.id)) {
        state = AsyncData([newMessage, ...current]);

        ref
            .read(conversationViewModelProvider.notifier)
            .updateWarningThreadItemPreview(
              WarningThreadItem(
                id: id,
                reportRef: '',
                suspensionDeadline: DateTime.now(),
                isClosed: false,
                recipientName: newMessage.senderName,
                recipientAvatarUrl: newMessage.senderAvatarUrl,
                lastMessageBody: newMessage.body,
                lastMessageAt: newMessage.createdAt,
                lastMessageSenderType: newMessage.senderType,
                createdAt: newMessage.createdAt,
              ),
            );
      }
    }
  }

  Future<void> addIncomingMessage(WarningThreadMessageItem message) async {
    final current = state.value ?? [];
    if (current.any((m) => m.id == message.id)) return;
    state = AsyncData([message, ...current]);
  }

  Future<void> refresh() async {
    _currentPage = 1;
    _hasReachedMax = false;
    _isLoadingMore = false;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchPage(page: 1));
  }

  Future<GetAdminReceipentInfoByConversationidResponse>
  getAdminReceipentInfoByConversationId() async {
    final repo = ref.read(conversationRepositoryProvider);

    return repo.getReceipentInfoByConversationIdFromWarningThread(
      request: GetAdminReceipentInfoByConversationidRequest(conversationID: id),
    );
  }
}
