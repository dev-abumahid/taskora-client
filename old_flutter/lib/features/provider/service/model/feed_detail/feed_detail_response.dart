import 'package:service_marketplace_au_frontend/features/provider/home/model/get_job_details/get_job_details_response_data.dart';

/// Provider-specific model for GET /jobs/{id}
/// (the feed job detail endpoint used by providers).
/// Kept separate from the seeker's GetServiceDetailResponse so changes
/// to one don't break the other.

class FeedDetailResponse {
  final bool success;
  final int statusCode;
  final String message;
  final FeedDetailData data;

  const FeedDetailResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory FeedDetailResponse.fromJson(Map<String, dynamic> json) {
    return FeedDetailResponse(
      success: json['success'] as bool? ?? false,
      statusCode: json['statusCode'] as int? ?? 0,
      message: json['message'] as String? ?? '',
      data: FeedDetailData.fromJson(json['data'] as Map<String, dynamic>),
    );
  }
}

// ─── Data ─────────────────────────────────────────────────────────────────────

class FeedDetailData {
  final String id;
  final String jobRef;
  final String title;
  final String description;
  final String locationText;
  final double budgetPrice;
  final String currency;
  final String status;
  final Category? category;
  final List<FeedDetailPhoto> photos;
  final String postedBy;
  final String createdAt;
  final bool shortTerm;

  // Optional fields the API may or may not include
  final String? serviceDuration;
  final String? startDate;
  final String? endDate;
  final bool? isFlexibleTime;
  final String? startTime;
  final String? endTime;
  final String? frequency;
  final List<String>? scheduledDays;
  final double? totalHours;
  final String? totalHoursPeriod;
  final MyBid? myBid;

  const FeedDetailData({
    required this.id,
    required this.jobRef,
    required this.title,
    required this.description,
    required this.locationText,
    required this.budgetPrice,
    required this.status,
    required this.currency,
    required this.category,
    required this.photos,
    required this.postedBy,
    required this.createdAt,
    required this.shortTerm,
    this.serviceDuration,
    this.startDate,
    this.endDate,
    this.isFlexibleTime,
    this.startTime,
    this.endTime,
    this.frequency,
    this.scheduledDays,
    this.totalHours,
    this.totalHoursPeriod,
    this.myBid,
  });

  factory FeedDetailData.fromJson(Map<String, dynamic> json) {
    return FeedDetailData(
      id: json['id'] as String? ?? '',
      jobRef: json['jobRef'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      locationText: json['locationText'] as String? ?? '',
      budgetPrice: (json['budgetPrice'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? '',
      category: Category.fromJson(json["category"]),
      photos: (json['photos'] as List<dynamic>? ?? [])
          .map((x) => FeedDetailPhoto.fromJson(x as Map<String, dynamic>))
          .toList(),
      postedBy: json['postedBy'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      shortTerm: json['shortTerm'] as bool? ?? false,
      serviceDuration: json['serviceDuration'] as String?,
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      isFlexibleTime: json['isFlexibleTime'] as bool?,
      startTime: json['startTime'] as String?,
      endTime: json['endTime'] as String?,
      currency: json['currency'] as String,
      frequency: json['frequency'] as String?,
      scheduledDays: (json['scheduledDays'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      totalHours: json['totalHours'] != null
          ? double.tryParse(json['totalHours'].toString())
          : null,
      totalHoursPeriod: json['totalHoursPeriod'] as String?,
      myBid: json['myBid'] != null
          ? MyBid.fromJson(json['myBid'] as Map<String, dynamic>)
          : null,
    );
  }

  String get categoryName => category?.name ?? '';

  int get budgetPriceInt => budgetPrice.toInt();
}

// ─── MyBid ───────────────────────────────────────────────────────────────────

class MyBid {
  final String id;
  final int price;
  final String status;

  const MyBid({required this.id, required this.price, required this.status});

  factory MyBid.fromJson(Map<String, dynamic> json) {
    return MyBid(
      id: json['id'] as String? ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? '',
    );
  }
}

// ─── Photo ────────────────────────────────────────────────────────────────────

class FeedDetailPhoto {
  final String fileUrl;
  final int sortOrder;

  const FeedDetailPhoto({required this.fileUrl, required this.sortOrder});

  factory FeedDetailPhoto.fromJson(Map<String, dynamic> json) {
    return FeedDetailPhoto(
      fileUrl: json['fileUrl'] as String? ?? '',
      sortOrder: json['sortOrder'] as int? ?? 0,
    );
  }
}
