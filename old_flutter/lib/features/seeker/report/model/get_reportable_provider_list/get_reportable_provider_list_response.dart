import 'package:service_marketplace_au_frontend/features/seeker/report/model/get_reportable_provider_list/get_reportable_provider_list_response_data.dart';

class GetReportableUsersListResponse {
  final List<GetReportableProviderListResponseData> data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetReportableUsersListResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetReportableUsersListResponse.fromJson(Map<String, dynamic> json) {
    return GetReportableUsersListResponse(
      data: (json['data']['items'] as List<dynamic>)
          .map(
            (e) => GetReportableProviderListResponseData.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
