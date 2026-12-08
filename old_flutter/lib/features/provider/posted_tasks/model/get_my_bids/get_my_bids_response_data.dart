/*{
    "success": true,
    "statusCode": 200,
    "message": "My bids fetched successfully",
    "data": {
        "items": [
            {
                "id": "457df801-e75a-49e6-8c1e-919a8b3f6210",
                "status": "submitted",
                "price": 125,
                "currency": "AUD",
                "createdAt": "2026-04-30T09:56:42.825Z",
                "job": {
                    "id": "5c8965b9-d7fa-4512-a6e8-ed21d4eaf221",
                    "jobRef": "JOB-600594",
                    "title": "Clean my office",
                    "description": "I need my office to be cleaned ASAP",
                    "budgetPrice": 100,
                    "locationText": "Surry Hills, NSW",
                    "category": {
                        "id": "a65c6531-4335-488d-9344-c6cafb9ddb2b",
                        "name": "Cleaning (Domestic)"
                    },
                    "createdAt": "2026-04-30T09:50:29.880Z"
                }
            },
            {
                "id": "6090df25-917e-4779-b5cc-70f237a2d9ea",
                "status": "submitted",
                "price": 30,
                "currency": "AUD",
                "createdAt": "2026-04-28T18:42:53.134Z",
                "job": {
                    "id": "7bdfa961-66d7-42c9-8db1-1f7e4d79e81f",
                    "jobRef": "JOB-283835",
                    "title": "Clean my room",
                    "description": "I need someone to clean my room ASAP",
                    "budgetPrice": 15,
                    "locationText": "Surry Hills, NSW",
                    "category": {
                        "id": "a65c6531-4335-488d-9344-c6cafb9ddb2b",
                        "name": "Cleaning (Domestic)"
                    },
                    "createdAt": "2026-04-28T18:26:26.902Z"
                }
            },
            {
                "id": "9012afc5-9f6c-4576-8925-483d80ac3930",
                "status": "submitted",
                "price": 100,
                "currency": "AUD",
                "createdAt": "2026-04-28T17:50:43.563Z",
                "job": {
                    "id": "fb7b100d-bf29-4f14-af24-3b0993c7af1d",
                    "jobRef": "JOB-592773",
                    "title": "Room Cleanup",
                    "description": "room is diarty need cleanup",
                    "budgetPrice": 100,
                    "locationText": "usa",
                    "category": {
                        "id": "a65c6531-4335-488d-9344-c6cafb9ddb2b",
                        "name": "Cleaning (Domestic)"
                    },
                    "createdAt": "2026-04-28T17:46:26.442Z"
                }
            },
            {
                "id": "2021e6a5-b076-4330-a296-ca73d7245b9f",
                "status": "submitted",
                "price": 12500,
                "currency": "AUD",
                "createdAt": "2026-04-28T12:43:49.428Z",
                "job": {
                    "id": "08ef8982-4fad-43d7-aabe-9b3d5b0d3924",
                    "jobRef": "JOB-489474",
                    "title": "doory",
                    "description": "door locking not working!dsaasdasdhgh",
                    "budgetPrice": 10,
                    "locationText": "USA",
                    "category": {
                        "id": "6307329e-292e-4501-b6d9-2b9dc006064b",
                        "name": "Accountants"
                    },
                    "createdAt": "2026-04-28T09:53:22.567Z"
                }
            }
        ],
        "total": 7,
        "page": 1,
        "limit": 10,
        "totalPages": 1
    },
    "timestamp": "2026-04-20T05:52:22.082Z"
} */

import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetMyBidsResponseData {
  final List<BidItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetMyBidsResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetMyBidsResponseData.fromJson(Map<String, dynamic> json) {
    return GetMyBidsResponseData(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => BidItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? AppConstants.defaultLimitSize,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }
}

class BidItem {
  final String id;
  final String status;
  final double price;
  final String? currency;
  final String? createdAt;
  final String? updatedAt;
  final String? seekerName;
  final BidJob job;

  const BidItem({
    required this.id,
    required this.status,
    required this.price,
    this.currency,
    this.createdAt,
    this.updatedAt,
    this.seekerName,
    required this.job,
  });

  factory BidItem.fromJson(Map<String, dynamic> json) {
    return BidItem(
      id: json['id'] as String,
      status: json['status'] as String,
      price: (json['price'] ?? 0).toDouble(),
      currency: json['currency'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      seekerName: json['seekerName'] as String?,
      job: BidJob.fromJson(json['job'] as Map<String, dynamic>),
    );
  }
}

class BidJob {
  final String id;
  final String? jobRef;
  final String title;
  final String? description;
  final double? budgetPrice;
  final String? locationText;
  final BidCategory? category;
  final String? createdAt;

  const BidJob({
    required this.id,
    this.jobRef,
    required this.title,
    this.description,
    this.budgetPrice,
    this.locationText,
    this.category,
    this.createdAt,
  });

  factory BidJob.fromJson(Map<String, dynamic> json) {
    return BidJob(
      id: json['id'] as String,
      jobRef: json['jobRef'] as String?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      budgetPrice: (json['budgetPrice'] ?? 0).toDouble(),
      locationText: json['locationText'] as String?,
      category: json['category'] != null
          ? BidCategory.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      createdAt: json['createdAt'] as String?,
    );
  }
}

class BidCategory {
  final String id;
  final String name;

  const BidCategory({required this.id, required this.name});

  factory BidCategory.fromJson(Map<String, dynamic> json) {
    return BidCategory(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
    );
  }
}
