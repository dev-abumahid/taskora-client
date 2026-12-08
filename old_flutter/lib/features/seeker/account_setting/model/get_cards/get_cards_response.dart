import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_cards/get_cards_response_data.dart';

class GetCardsResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final List<GetCardsResponseData>? data;
  final String? timestamp;

  GetCardsResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetCardsResponse.fromJson(Map<String, dynamic> json) {
    return GetCardsResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? (json['data'] as List)
                .map((i) => GetCardsResponseData.fromJson(i))
                .toList()
          : null,
      timestamp: json['timestamp'],
    );
  }
}
