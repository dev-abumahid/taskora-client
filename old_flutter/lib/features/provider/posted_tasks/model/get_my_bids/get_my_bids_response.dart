import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_bids/get_my_bids_response_data.dart';

/*{
    "success": true,
    "statusCode": 200,
    "message": "My bids fetched successfully",
    "data": {
        "items": [
            {
                "id": "string",
                "status": "submitted",
                "price": 0,
                "currency": "string",
                "createdAt": "2026-05-07T13:06:03.265Z",
                "job": {
                    "id": "string",
                    "jobRef": "string",
                    "title": "string",
                    "description": {},
                    "budgetPrice": {},
                    "locationText": {},
                    "category": {},
                    "createdAt": "2026-05-07T13:06:03.265Z"
                }
            }
        ],
        "total": 1,
        "page": 1,
        "limit": 10,
        "totalPages": 1
    },
    "timestamp": "2026-04-20T05:52:22.082Z"
} */

class GetMyBidsResponse {
  final GetMyBidsResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetMyBidsResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetMyBidsResponse.fromJson(Map<String, dynamic> json) {
    return GetMyBidsResponse(
      data: GetMyBidsResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
