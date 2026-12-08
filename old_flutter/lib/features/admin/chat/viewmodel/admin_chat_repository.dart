import 'package:flutter/foundation.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:typed_data';
import 'dart:convert';

import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_sm_message_export/get_sm_message_export_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_support_tickets_message/get_support_tickets_message_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_support_tickets_message/get_support_tickets_message_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_warning_threads_message/get_warning_threads_message_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_warning_threads_message/get_warning_threads_message_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_wt_message_export/get_wt_message_export_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_close_warning_thread/post_close_warning_thread_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_mark_read_support_tickets/post_mark_read_support_tickets_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_mark_read_warning_threads/post_mark_read_warning_threads_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_support_tickets/get_all_support_tickets_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_support_tickets/get_all_support_tickets_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_admin_warning_threads/get_all_admin_warning_threads_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_admin_warning_threads/get_all_admin_warning_threads_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_support_message_count/get_support_message_count_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_wt_message_count/get_wt_message_count_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_support_tickets_message/post_support_tickets_message_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_support_tickets_message/post_support_tickets_message_response.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_warning_threads_message/post_warning_threads_message_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_warning_threads_message/post_warning_threads_message_response.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_response.dart';

final adminConversationRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(),
);

class ChatRepository {
  // ✅ GET admin receipent info by conversationId (Warning Thread)
  Future<GetAdminReceipentInfoByConversationidResponse>
  getAdminReceipentInfoByConversationIdFromWarningThread({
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
  getAdminReceipentInfoByConversationIdFromSupportTicket({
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
      AppEndpoints.adminSupportTickets,
      queryParameters: request.toQueryParameterJson(),
    );
    return GetAllSupportTicketsResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // ✅ GET warning threads
  Future<GetAllAdminWarningThreadsResponseModel> fetchWarningThreads(
    GetAllAdminWarningThreadsRequestModel request,
  ) async {
    final response = await ApiClient.instance.get(
      AppEndpoints.adminWarningThreads,
      queryParameters: request.toQueryParameterJson(),
    );
    return GetAllAdminWarningThreadsResponseModel.fromJson(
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

  // ✅ GET support ticket messages
  Future<GetSupportTicketMessagesResponseModel> fetchSupportTicketMessages(
    GetSupportTicketsMessageRequestModel request,
  ) async {
    final response = await ApiClient.instance.get(
      AppEndpoints.adminSupportTicketsMessages.replaceAll('{id}', request.id),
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
      AppEndpoints.adminWarningThreadsMessages.replaceAll('{id}', request.id),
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
    await ApiClient.instance.post(
      AppEndpoints.supportTicketsRead.replaceAll('{id}', request.id),
    );
    // Reuse PatchMessageReadResponse even though it's a different signature
    return PatchMessageReadResponse(success: true);
  }

  // ✅ POST mark warning threads as read
  Future<PatchMessageReadResponse> markWarningThreadsAsRead(
    PostMarkReadWarningThreadsRequestModel request,
  ) async {
    await ApiClient.instance.post(
      AppEndpoints.warningThreadsRead.replaceAll('{id}', request.id),
    );
    return PatchMessageReadResponse(success: true);
  }

  // ✅ POST close warning thread
  Future<void> closeWarningThread(
    PostCloseWarningThreadRequestModel request,
  ) async {
    await ApiClient.instance.post(
      AppEndpoints.adminWarningThreadsClose.replaceAll('{id}', request.id),
    );
  }

  // ✅ GET export support messages
  Future<Uint8List> exportSupportMessages(
    GetSmMessageExportRequestModel request,
  ) async {
    final response = await ApiClient.instance.get(
      AppEndpoints.adminSupportTicketsExport.replaceAll('{id}', request.id),
    );
    final base64String = response.data['data']['data'] as String;
    return base64Decode(base64String);
  }

  // ✅ GET export warning thread messages
  Future<Uint8List> exportWarningThreadMessages(
    GetWtMessageExportRequestModel request,
  ) async {
    final response = await ApiClient.instance.get(
      AppEndpoints.adminWarningThreadsExport.replaceAll('{id}', request.id),
    );
    final base64String = response.data['data']['data'] as String;
    return base64Decode(base64String);
  }

  // ✅ POST send support ticket message
  Future<PostSupportTicketsMessageResponse> sendSupportTicketMessage(
    PostSupportTicketsMessageRequestModel request,
  ) async {
    final response = await ApiClient.instance.post(
      AppEndpoints.adminSupportTicketsMessages.replaceAll('{id}', request.id),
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
      AppEndpoints.adminWarningThreadsMessages.replaceAll('{id}', request.id),
      data: request.toJson(),
    );
    return PostWarningThreadsMessageResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}

// Dummy response class for mark-as-read operations that lack a dedicated response model
class PatchMessageReadResponse {
  final bool success;
  const PatchMessageReadResponse({required this.success});
}
