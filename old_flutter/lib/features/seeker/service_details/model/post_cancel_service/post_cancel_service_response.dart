import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_cancel_service/post_cancel_service_response_data.dart';

class PostCancelServiceResponse {
  final PostCancelServiceResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const PostCancelServiceResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory PostCancelServiceResponse.fromJson(Map<String, dynamic> json) {
    return PostCancelServiceResponse(
      data: PostCancelServiceResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
