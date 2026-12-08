import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_bids_list/get_bids_list_response_data.dart';

class GetBidsListResponse {
  final GetBidsListResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetBidsListResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetBidsListResponse.fromJson(Map<String, dynamic> json) {
    return GetBidsListResponse(
      data: GetBidsListResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
