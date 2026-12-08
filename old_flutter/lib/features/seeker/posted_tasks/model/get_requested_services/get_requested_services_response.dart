import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_requested_services/get_requested_services_response_data.dart';

/* {
    "success": true,
    "statusCode": 200,
    "message": "My requested services fetched successfully",
    "data": {
        "items": [
            {
                "id": "f4e0893c-dc5a-4aac-905d-d1bd895f6158",
                "jobRef": "JOB-268042",
                "title": "Fix leaking kitchen sink",
                "description": "Water is dripping under the sink when the tap runs. Need someone this week.",
                "locationText": "123 Example St, Sydney NSW 2000",
                "budgetPrice": 15000,
                "status": "posted",
                "category": {
                    "id": "a65c6531-4335-488d-9344-c6cafb9ddb2b",
                    "name": "Cleaning (Domestic)"
                },
                "createdAt": "2026-04-17T05:57:26.889Z",
                "bidCount": 0,
                "topBidPrice": null
            }
        ],
        "total": 1,
        "page": 1,
        "limit": 10,
        "totalPages": 1
    },
    "timestamp": "2026-04-17T06:12:46.893Z"
} */

class GetRequestedServicesResponse {
  final GetRequestedServicesResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetRequestedServicesResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetRequestedServicesResponse.fromJson(Map<String, dynamic> json) {
    return GetRequestedServicesResponse(
      data: GetRequestedServicesResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
