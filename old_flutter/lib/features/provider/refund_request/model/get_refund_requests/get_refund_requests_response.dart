import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests/get_refund_requests_response_data.dart';

class GetRefundRequestsResponse {
  final GetRefundRequestsResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetRefundRequestsResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetRefundRequestsResponse.fromJson(Map<String, dynamic> json) {
    return GetRefundRequestsResponse(
      data: GetRefundRequestsResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
