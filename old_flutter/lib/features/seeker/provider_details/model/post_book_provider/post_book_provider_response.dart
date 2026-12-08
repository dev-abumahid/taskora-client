import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/post_book_provider/post_book_provider_response_data.dart';

class PostBookProviderResponse {
  final PostBookProviderResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const PostBookProviderResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory PostBookProviderResponse.fromJson(Map<String, dynamic> json) {
    return PostBookProviderResponse(
      data: PostBookProviderResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
