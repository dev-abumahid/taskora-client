import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/get_provider_detail/get_provider_detail_response_data.dart';

class GetProviderDetailResponse {
  final GetProviderDetailResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetProviderDetailResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetProviderDetailResponse.fromJson(Map<String, dynamic> json) {
    // Handle both wrapped { success, data: {...} } and direct { id, ... } responses
    final Map<String, dynamic> dataJson = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;
    return GetProviderDetailResponse(
      data: GetProviderDetailResponseData.fromJson(dataJson),
      success: json['success'] as bool? ?? true,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 200,
      message: json['message'] as String? ?? '',
      timestamp: json['timestamp'] as String? ?? '',
    );
  }
}
