/*{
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
                "assignedAt": null,
                "selectedProviderInfo": null,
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
    "timestamp": "2026-04-20T05:52:22.082Z"
} */

import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetMyServicesResponseData {
  final List<ServiceItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetMyServicesResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetMyServicesResponseData.fromJson(Map<String, dynamic> json) {
    return GetMyServicesResponseData(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => ServiceItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? AppConstants.defaultLimitSize,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }
}

class ServiceItem {
  final String id;
  final String title;
  final dynamic description;
  final dynamic locationText;
  final double price;
  final String status;
  final String? jobRef;
  final String? categoryName;
  final Map<String, dynamic>? selectedProviderInfo;
  final String? createdAt;
  final int bidCount;
  final String? assignedAt;

  const ServiceItem({
    required this.id,
    required this.title,
    required this.description,
    required this.locationText,
    required this.price,
    required this.status,
    this.jobRef,
    this.categoryName,
    this.selectedProviderInfo,
    this.createdAt,
    required this.bidCount,
    this.assignedAt,
  });

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'],
      locationText: json['locationText'],
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String,
      jobRef: json['jobRef'] as String?,
      categoryName: json['categoryName'] as String?,
      selectedProviderInfo:
          json['selectedProviderInfo'] as Map<String, dynamic>?,
      createdAt: json['createdAt'] as String?,
      bidCount: json['bidCount'] as int? ?? 0,
      assignedAt: json['assignedAt'],
    );
  }

  static List<ServiceItem> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((item) => ServiceItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
