import 'package:service_marketplace_au_frontend/features/admin/reports/model/post_warn_user/post_warn_user_response_data.dart';

class PostWarnUserResponse {
  final PostSuspendUserData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const PostWarnUserResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory PostWarnUserResponse.fromJson(Map<String, dynamic> json) {
    return PostWarnUserResponse(
      data: PostSuspendUserData.fromJson(json['data'] as Map<String, dynamic>),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
