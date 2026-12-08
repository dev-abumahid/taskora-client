import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_bid_counts/get_bid_counts_response_data.dart';

class GetBidCountsResponse {
  final GetBidCountsResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetBidCountsResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetBidCountsResponse.fromJson(Map<String, dynamic> json) {
    return GetBidCountsResponse(
      data: GetBidCountsResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
