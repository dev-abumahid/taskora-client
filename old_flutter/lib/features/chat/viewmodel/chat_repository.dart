import 'package:flutter/foundation.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_all_warning_threads/get_all_warning_threads_request_model.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_all_warning_threads/get_all_warning_threads_response_model.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_conversation/get_conversation_request.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_conversation/get_conversation_response.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_messages/get_messages_request.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_messages/get_messages_response.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/patch_message_read/patch_message_read_request.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/patch_message_read/patch_message_read_response.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_conversation/post_conversation_request.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_conversation/post_conversation_response.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_message/post_message_request.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_message/post_message_response.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_receipent_info_by_conversationid/get_receipent_info_by_conversationid_response.dart';

import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_support_tickets_message/get_support_tickets_message_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_support_tickets_message/get_support_tickets_message_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_warning_threads_message/get_warning_threads_message_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_warning_threads_message/get_warning_threads_message_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_mark_read_support_tickets/post_mark_read_support_tickets_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_mark_read_warning_threads/post_mark_read_warning_threads_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_support_tickets/get_all_support_tickets_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_support_tickets/get_all_support_tickets_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_support_message_count/get_support_message_count_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_wt_message_count/get_wt_message_count_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_support_tickets_message/post_support_tickets_message_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_support_tickets_message/post_support_tickets_message_response.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_warning_threads_message/post_warning_threads_message_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_warning_threads_message/post_warning_threads_message_response.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_response.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/model/get_message_count/get_message_count_response_model.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

final conversationRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(),
);

class ChatRepository {
  Future<GetConversationResponse> fetchConversations({
    int page = 1,
    int limit = AppConstants.defaultLimitSize,
    String? sortBy,
    String? order,
    String? search,
  }) async {
    try {
      final request = GetConversationRequest(
        page: page,
        limit: limit,
        sortBy: sortBy ?? 'createdAt',
        order: order ?? 'DESC',
        search: search,
      );

      final response = await ApiClient.instance.get(
        AppEndpoints.conversations,
        queryParameters: request.toQueryParameterJson(),
      );

      debugPrint('Fetch Conversations Success: ${response.data}');

      return GetConversationResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchConversations): $e');
      rethrow;
    }
  }

  // ✅ POST create/start conversation
  Future<PostConversationResponse> createConversation({
    required String recipientId,
    required String body,
    String? jobId,
  }) async {
    final request = PostConversationRequest(
      recipentID: recipientId,
      body: body,
      jobID: jobId,
    );

    final response = await ApiClient.instance.post(
      AppEndpoints.conversations,
      data: request.toJson(),
    );

    return PostConversationResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ GET messages (paginated)
  Future<GetMessagesResponse> fetchMessages({
    required String conversationID,
    int page = 1,
    int limit = AppConstants.defaultLimitSize,
    String? sortBy,
    String? order,
    String? search,
  }) async {
    try {
      final request = GetMessagesRequest(
        conversationID: conversationID,
        page: page,
        limit: limit,
        sortBy: sortBy ?? 'createdAt',
        order: order ?? 'DESC',
        search: search ?? '',
      );

      final response = await ApiClient.instance.get(
        AppEndpoints.conversationMessages.replaceAll('{id}', conversationID),
        queryParameters: request.toQueryParameterJson(),
      );

      debugPrint('Fetch Messages Success: ${response.data}');

      return GetMessagesResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchMessagesConversation): $e');
      rethrow;
    }
  }

  // ✅ POST sendMessage
  Future<PostMessagesResponse> sendMessage({
    required String conversationID,
    required String message,
    List<PostMessageAttachment>? attachments,
  }) async {
    final request = PostMessageRequest(
      conversationID: conversationID,
      body: message,
      attachments: attachments,
    );

    final response = await ApiClient.instance.post(
      AppEndpoints.conversationMessages.replaceAll('{id}', conversationID),
      data: request.toJson(),
    );

    return PostMessagesResponse.fromJson(response.data as Map<String, dynamic>);
  }

  // ✅ PATCH markAsRead
  Future<PatchMessageReadResponse> markMessageAsRead({
    required String conversationID,
  }) async {
    final request = PatchMessageReadRequest(conversationID: conversationID);

    final response = await ApiClient.instance.patch(
      AppEndpoints.conversationMessagesRead.replaceAll(
        '{id}',
        request.conversationID,
      ),
    );
    return PatchMessageReadResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ GET recipient info by conversationId (GET /api/conversations/{id})
  Future<GetReceipentInfoByConversationidResponse>
  getRecipientInfoByConversationId({required String conversationId}) async {
    // NOTE: endpoint is not present in AppEndpoints
    final response = await ApiClient.instance.get(
      AppEndpoints.conversationswithID.replaceAll('{id}', conversationId),
    );

    return GetReceipentInfoByConversationidResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ GET admin receipent info by conversationId (Warning Thread)
  Future<GetAdminReceipentInfoByConversationidResponse>
  getReceipentInfoByConversationIdFromWarningThread({
    required GetAdminReceipentInfoByConversationidRequest request,
  }) async {
    final response = await ApiClient.instance.get(
      AppEndpoints.warningThreadswithID.replaceAll(
        '{id}',
        request.conversationID,
      ),
    );

    return GetAdminReceipentInfoByConversationidResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ GET admin receipent info by conversationId (Support Ticket)
  Future<GetAdminReceipentInfoByConversationidResponse>
  getReceipentInfoByConversationIdFromSupportTicket({
    required GetAdminReceipentInfoByConversationidRequest request,
  }) async {
    final response = await ApiClient.instance.get(
      AppEndpoints.supportTicketswithID.replaceAll(
        '{id}',
        request.conversationID,
      ),
    );

    return GetAdminReceipentInfoByConversationidResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ GET support tickets
  Future<GetAllSupportTicketsResponseModel> fetchSupportTickets(
    GetAllSupportTicketsRequestModel request,
  ) async {
    final response = await ApiClient.instance.get(
      AppEndpoints.supportTickets,
      queryParameters: request.toQueryParameterJson(),
    );
    return GetAllSupportTicketsResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ GET warning threads
  Future<GetAllWarningThreadsResponseModel> fetchWarningThreads(
    GetAllWarningThreadsRequestModel request,
  ) async {
    final response = await ApiClient.instance.get(
      AppEndpoints.warningThreads,
      queryParameters: request.toQueryParameterJson(),
    );
    return GetAllWarningThreadsResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ GET support message count
  Future<GetSupportMessageCountResponseModel> getSupportMessageCount() async {
    final response = await ApiClient.instance.get(
      AppEndpoints.supportTicketsCounts,
    );
    return GetSupportMessageCountResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ GET warning thread message count
  Future<GetWtMessageCountResponseModel> getWtMessageCount() async {
    final response = await ApiClient.instance.get(
      AppEndpoints.warningThreadsCounts,
    );
    return GetWtMessageCountResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ GET warning thread message count
  Future<GetMessageCountResponseModel> getMessageCount() async {
    final response = await ApiClient.instance.get(AppEndpoints.messageCounts);
    return GetMessageCountResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ GET support ticket messages
  Future<GetSupportTicketMessagesResponseModel> fetchSupportTicketMessages(
    GetSupportTicketsMessageRequestModel request,
  ) async {
    final response = await ApiClient.instance.get(
      AppEndpoints.supportTicketsMessages.replaceAll('{id}', request.id),
      queryParameters: request.toQueryParameterJson(),
    );
    return GetSupportTicketMessagesResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ GET warning thread messages
  Future<GetWarningThreadsMessageResponseModel> fetchWarningThreadMessages(
    GetWarningThreadsMessageRequestModel request,
  ) async {
    final response = await ApiClient.instance.get(
      AppEndpoints.warningThreadsMessages.replaceAll('{id}', request.id),
      queryParameters: request.toQueryParameterJson(),
    );
    return GetWarningThreadsMessageResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ POST mark support tickets as read
  Future<PatchMessageReadResponse> markSupportTicketsAsRead(
    PostMarkReadSupportTicketsRequestModel request,
  ) async {
    final response = await ApiClient.instance.post(
      AppEndpoints.supportTicketsRead.replaceAll('{id}', request.id),
    );
    // Reuse PatchMessageReadResponse even though it's a different signature
    return PatchMessageReadResponse.fromJson(response.data);
  }

  // ✅ POST mark warning threads as read
  Future<PatchMessageReadResponse> markWarningThreadsAsRead(
    PostMarkReadWarningThreadsRequestModel request,
  ) async {
    final response = await ApiClient.instance.post(
      AppEndpoints.warningThreadsRead.replaceAll('{id}', request.id),
    );
    return PatchMessageReadResponse.fromJson(response.data);
  }

  // ✅ POST send support ticket message
  Future<PostSupportTicketsMessageResponse> sendSupportTicketMessage(
    PostSupportTicketsMessageRequestModel request,
  ) async {
    final response = await ApiClient.instance.post(
      AppEndpoints.supportTicketsMessages.replaceAll('{id}', request.id),
      data: request.toJson(),
    );
    return PostSupportTicketsMessageResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ POST send warning thread message
  Future<PostWarningThreadsMessageResponse> sendWarningThreadMessage(
    PostWarningThreadsMessageRequestModel request,
  ) async {
    final response = await ApiClient.instance.post(
      AppEndpoints.warningThreadsMessages.replaceAll('{id}', request.id),
      data: request.toJson(),
    );
    return PostWarningThreadsMessageResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}
