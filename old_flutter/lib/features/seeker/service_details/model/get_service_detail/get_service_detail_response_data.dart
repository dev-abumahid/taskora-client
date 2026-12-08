class GetServiceDetailResponseData {
  final String id;
  final String jobRef;
  final String title;
  final String description;
  final String locationText;
  final double budgetPrice;
  final double? topBidPrice;
  final double? acceptedOfferPrice;
  final String? budgetPeriod;
  final String status;
  final Map<String, dynamic> category;
  final String? serviceDuration;
  final String? startDate;
  final String? endDate;
  final bool? isFlexibleTime;
  final String? startTime;
  final String? endTime;
  final String? frequency;
  final List<String>? scheduledDays;
  final String? totalHours;
  final String? totalHoursPeriod;
  final List<GetServiceDetailPhoto> photos;
  final String postedBy;
  final String createdAt;
  final bool shortTerm;
  final bool hasReviewed;
  final bool subscriptionActive;
  final List<GetServiceDetailStatusRail> statusRail;
  final SelectedProviderInfo? selectedProviderInfo;
  final String? paymentStatus;
  final String? refundReason;
  final Refund? refund;
  final String currency;
  final double totalBudget;

  const GetServiceDetailResponseData({
    required this.id,
    required this.jobRef,
    required this.title,
    required this.description,
    required this.locationText,
    required this.budgetPrice,
    required this.acceptedOfferPrice,
    required this.topBidPrice,
    this.budgetPeriod,
    required this.status,
    required this.category,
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
    this.refund,
    required this.subscriptionActive,
    required this.photos,
    required this.postedBy,
    required this.createdAt,
    required this.shortTerm,
    required this.statusRail,
    this.selectedProviderInfo,
    this.paymentStatus,
    this.refundReason,
    required this.hasReviewed,
    required this.currency,
    required this.totalBudget,
  });

  factory GetServiceDetailResponseData.fromJson(Map<String, dynamic> json) {
    return GetServiceDetailResponseData(
      id: json['id'] as String,
      jobRef: json['jobRef'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      locationText: json['locationText'] as String,
      budgetPrice: (json['budgetPrice'] as num).toDouble(),
      topBidPrice: json['topBidPrice'] != null
          ? (json['topBidPrice'] as num).toDouble()
          : null,
      acceptedOfferPrice: json['acceptedOfferPrice'] != null
          ? (json['acceptedOfferPrice'] as num).toDouble()
          : null,
      budgetPeriod: json['budgetPeriod'] as String?,
      status: json['status'] as String,
      category: json['category'] as Map<String, dynamic>,
      serviceDuration: json['serviceDuration'] as String?,
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      isFlexibleTime: json['isFlexibleTime'] as bool?,
      startTime: json['startTime'] as String?,
      endTime: json['endTime'] as String?,
      currency: json['currency'] as String,
      frequency: json['frequency'] as String?,
      scheduledDays: json['scheduledDays'] != null
          ? List<String>.from(json['scheduledDays'] as List)
          : null,
      totalHours: json['totalHours']?.toString(),
      totalHoursPeriod: json['totalHoursPeriod'] as String?,
      photos: (json['photos'] as List)
          .map((x) => GetServiceDetailPhoto.fromJson(x as Map<String, dynamic>))
          .toList(),
      postedBy: json['postedBy'] as String,
      createdAt: json['createdAt'] as String,
      shortTerm: json['shortTerm'] as bool,
      subscriptionActive: json['subscriptionActive'] as bool,
      hasReviewed: json['hasReviewed'] as bool,
      statusRail: (json['statusRail'] as List)
          .map(
            (x) =>
                GetServiceDetailStatusRail.fromJson(x as Map<String, dynamic>),
          )
          .toList(),
      selectedProviderInfo: json['selectedProviderInfo'] != null
          ? SelectedProviderInfo.fromJson(
              json['selectedProviderInfo'] as Map<String, dynamic>,
            )
          : null,
      refund: json['refund'] != null
          ? Refund.fromJson(json['refund'] as Map<String, dynamic>)
          : null,
      paymentStatus: json['paymentStatus'] as String?,
      refundReason: json['refundReason'] as String?,
      totalBudget: (json['totalBudget'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'jobRef': jobRef,
    'title': title,
    'description': description,
    'locationText': locationText,
    'budgetPrice': budgetPrice,
    'topBidPrice': topBidPrice,
    'acceptedOfferPrice': acceptedOfferPrice,
    'budgetPeriod': budgetPeriod,
    'status': status,
    'category': category,
    'serviceDuration': serviceDuration,
    'startDate': startDate,
    'endDate': endDate,
    'isFlexibleTime': isFlexibleTime,
    'startTime': startTime,
    'endTime': endTime,
    'frequency': frequency,
    'scheduledDays': scheduledDays,
    'totalHours': totalHours,
    'totalHoursPeriod': totalHoursPeriod,
    'photos': photos.map((x) => x.toJson()).toList(),
    'postedBy': postedBy,
    'createdAt': createdAt,
    'shortTerm': shortTerm,
    'subscriptionActive': subscriptionActive,
    'hasReviewed': hasReviewed,
    'statusRail': statusRail.map((x) => x.toJson()).toList(),
    'selectedProviderInfo': selectedProviderInfo?.toJson(),
    'paymentStatus': paymentStatus,
    'refundReason': refundReason,
    'refund': refund,
  };
}

class SelectedProviderInfo {
  final String? avatarUrl;
  final double avgRating;
  final String? businessName;

  const SelectedProviderInfo({
    required this.avatarUrl,
    required this.avgRating,
    required this.businessName,
  });

  factory SelectedProviderInfo.fromJson(Map<String, dynamic> json) {
    return SelectedProviderInfo(
      avatarUrl: json['avatarUrl'] as String?,
      avgRating: (json['avgRating'] as num).toDouble(),
      businessName: json['businessName'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'avatarUrl': avatarUrl,
    'avgRating': avgRating,
    'businessName': businessName,
  };
}

class GetServiceDetailPhoto {
  final String fileUrl;
  final int sortOrder;

  const GetServiceDetailPhoto({required this.fileUrl, required this.sortOrder});

  factory GetServiceDetailPhoto.fromJson(Map<String, dynamic> json) {
    return GetServiceDetailPhoto(
      fileUrl: json['fileUrl'] as String,
      sortOrder: json['sortOrder'] as int,
    );
  }

  Map<String, dynamic> toJson() => {'fileUrl': fileUrl, 'sortOrder': sortOrder};
}

class GetServiceDetailStatusRail {
  final String step;
  final String state;

  const GetServiceDetailStatusRail({required this.step, required this.state});

  factory GetServiceDetailStatusRail.fromJson(Map<String, dynamic> json) {
    return GetServiceDetailStatusRail(
      step: json['step'] as String,
      state: json['state'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'step': step, 'state': state};
}

class Refund {
  final String status;
  final double amount;
  final String reason;
  final String? comment;
  final List<String>? attachments;

  const Refund({
    required this.status,
    required this.amount,
    required this.reason,
    required this.comment,
    required this.attachments,
  });

  factory Refund.fromJson(Map<String, dynamic> json) {
    return Refund(
      status: json['status'] as String,
      amount: (json['amount'] as num).toDouble(),
      reason: json['reason'] as String,
      comment: json['comment'] as String?,
      attachments: json['attachments'] != null
          ? List<String>.from(json['attachments'] as List)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status,
    'amount': amount,
    'reason': reason,
    'comment': comment,
    'attachments': attachments,
  };
}
