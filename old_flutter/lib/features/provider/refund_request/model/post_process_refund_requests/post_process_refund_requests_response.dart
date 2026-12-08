import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/post_process_refund_requests/post_process_refund_requests_response_data.dart';

class PostProcessRefundRequestsResponse {
  final PostProcessRefundRequestsResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const PostProcessRefundRequestsResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory PostProcessRefundRequestsResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return PostProcessRefundRequestsResponse(
      data: PostProcessRefundRequestsResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
