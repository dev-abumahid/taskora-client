import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_conversation/post_conversation_request.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_conversation/post_conversation_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_bids_list/get_bids_list_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_bids_list/get_bids_list_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/patch_decline_bid/patch_decline_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/patch_decline_bid/patch_decline_bid_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_select_bid/post_select_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_select_bid/post_select_bid_response.dart';

final bidsListRepositoryProvider = Provider<BidsListRepository>(
  (ref) => BidsListRepository(),
);

class BidsListRepository {
  Future<GetBidsListResponse> getAllBidsFromJob({
    required GetBidsListRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.getBidsList.replaceAll('{id}', request.id),
        queryParameters: request.toQueryParameters(),
      );

      debugPrint('Get Bids List Success: ${response.data}');

      return GetBidsListResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getAllBidsFromJob): $e');
      rethrow;
    }
  }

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

  Future<PatchDeclineBidResponse> declineBidder({
    required PatchDeclineBidRequest request,
  }) async {
    final response = await ApiClient.instance.patch(
      AppEndpoints.declineBid.replaceAll('{id}', request.bidID),
    );

    return PatchDeclineBidResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<PostSelectBidResponse> selectBid({
    required PostSelectBidRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.selectBid.replaceAll('{jobId}', request.jobID),
        data: request.toBodyJson(),
      );

      return PostSelectBidResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (selectBid): $e');
      rethrow;
    }
  }
}
