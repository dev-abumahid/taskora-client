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

class GetRequestedServicesResponseData {
  final List<ServiceItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetRequestedServicesResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetRequestedServicesResponseData.fromJson(Map<String, dynamic> json) {
    return GetRequestedServicesResponseData(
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
  final String jobRef;
  final String title;
  final String description;
  final String locationText;
  final double budgetPrice;
  final String status;
  final ServiceCategory category;
  final SelectedProviderInfo? selectedProviderInfo;
  final String createdAt;
  final int bidCount;
  final double? topBidPrice;
  final String duration;
  final bool isLongTerm;
  final bool hasReviewed;
  final String? currency;
  final double totalBudget;

  const ServiceItem({
    required this.id,
    required this.jobRef,
    required this.title,
    required this.description,
    required this.locationText,
    required this.budgetPrice,
    required this.status,
    required this.category,
    this.selectedProviderInfo,
    required this.createdAt,
    required this.bidCount,
    required this.topBidPrice,
    required this.duration,
    required this.isLongTerm,
    required this.hasReviewed,
    this.currency,
    required this.totalBudget,
  });

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      id: json['id'] as String? ?? '',
      jobRef: json['jobRef'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      locationText: json['locationText'] as String? ?? '',
      budgetPrice: (json['budgetPrice'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? '',
      category: ServiceCategory.fromJson(
        json['category'] as Map<String, dynamic>? ?? {},
      ),
      selectedProviderInfo: json['selectedProviderInfo'] != null
          ? SelectedProviderInfo.fromJson(
              json['selectedProviderInfo'] as Map<String, dynamic>,
            )
          : null,
      createdAt: json['createdAt'] as String? ?? '',
      bidCount: json['bidCount'] as int? ?? 0,
      topBidPrice: (json['topBidPrice'] as num?)?.toDouble(),
      duration: json['duration'] as String? ?? '',
      isLongTerm: json['isLongTerm'] as bool? ?? false,
      hasReviewed: json['hasReviewed'] as bool? ?? false,
      currency: json['currency'],
      totalBudget: (json['totalBudget'] as num?)?.toDouble() ?? 0.0,
    );
  }

  static List<ServiceItem> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((item) => ServiceItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

class ServiceCategory {
  final String id;
  final String name;

  const ServiceCategory({required this.id, required this.name});

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    return ServiceCategory(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }
}

class SelectedProviderInfo {
  final String? businessName;
  final String? avatarUrl;
  final double avgRating;
  final List<String> categoryNames;

  const SelectedProviderInfo({
    this.businessName,
    this.avatarUrl,
    required this.avgRating,
    required this.categoryNames,
  });

  factory SelectedProviderInfo.fromJson(Map<String, dynamic> json) {
    return SelectedProviderInfo(
      businessName: json['businessName'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0.0,
      categoryNames:
          (json['categoryNames'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }
}
