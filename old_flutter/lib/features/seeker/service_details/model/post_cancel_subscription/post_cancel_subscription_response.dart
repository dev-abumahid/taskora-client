import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_cancel_subscription/post_cancel_subscription_response_data.dart';

class PostCancelSubscriptionResponse {
  final PostCancelSubscriptionResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const PostCancelSubscriptionResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory PostCancelSubscriptionResponse.fromJson(Map<String, dynamic> json) {
    return PostCancelSubscriptionResponse(
      data: PostCancelSubscriptionResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
