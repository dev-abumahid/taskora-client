import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/add_card/add_card_response_data.dart';

class AddCardResponse {
  final bool success;
  final int statusCode;
  final String message;
  final AddCardResponseData data;
  final String timestamp;

  AddCardResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  factory AddCardResponse.fromJson(Map<String, dynamic> json) {
    return AddCardResponse(
      success: json['success'] as bool? ?? false,
      statusCode: json['statusCode'] as int? ?? 0,
      message: json['message'] as String? ?? '',
      data: AddCardResponseData.fromJson(json['data'] as Map<String, dynamic>),
      timestamp: json['timestamp'] as String? ?? '',
    );
  }
}
