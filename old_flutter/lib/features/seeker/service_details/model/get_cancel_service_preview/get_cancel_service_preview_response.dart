import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_cancel_service_preview/get_cancel_service_preview_response_data.dart';

class GetCancelServicePreviewResponse {
  final GetCancelServicePreviewResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetCancelServicePreviewResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetCancelServicePreviewResponse.fromJson(Map<String, dynamic> json) {
    return GetCancelServicePreviewResponse(
      data: GetCancelServicePreviewResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
