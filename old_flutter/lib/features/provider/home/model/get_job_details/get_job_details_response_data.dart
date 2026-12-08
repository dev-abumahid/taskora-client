import 'dart:convert';

class GetJobDetailsResponseData {
  final String? id;
  final String? jobRef;
  final String? title;
  final String? description;
  final String? locationText;
  final String? serviceDuration;
  final bool? isFlexibleTime;
  final num? budgetPrice;
  final dynamic budgetPeriod;
  final DateTime? startDate;
  final dynamic endDate;
  final String? startTime;
  final String? endTime;
  final dynamic frequency;
  final dynamic scheduledDays;
  final dynamic totalHours;
  final dynamic totalHoursPeriod;
  final String? status;
  final Category? category;
  final List<Photo>? photos;
  final String? postedBy;
  final DateTime? createdAt;
  final bool? shortTerm;
  final String? currency;
  final bool? hasReviewed;
  final num? selectedBidPrice;
  final String? paymentStatus;
  final dynamic refundReason;
  final dynamic refund;
  final MyBid? myBid;
  final num? topBidPrice;
  final num? acceptedOfferPrice;

  GetJobDetailsResponseData({
    this.id,
    this.jobRef,
    this.title,
    this.description,
    this.locationText,
    this.serviceDuration,
    this.isFlexibleTime,
    this.budgetPrice,
    this.budgetPeriod,
    this.startDate,
    this.endDate,
    this.startTime,
    this.endTime,
    this.frequency,
    this.scheduledDays,
    this.totalHours,
    this.totalHoursPeriod,
    this.status,
    this.category,
    this.photos,
    this.postedBy,
    this.createdAt,
    this.shortTerm,
    this.currency,
    this.hasReviewed,
    this.selectedBidPrice,
    this.paymentStatus,
    this.refundReason,
    this.refund,
    this.myBid,
    this.topBidPrice,
    this.acceptedOfferPrice,
  });

  factory GetJobDetailsResponseData.fromRawJson(String str) =>
      GetJobDetailsResponseData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory GetJobDetailsResponseData.fromJson(Map<String, dynamic> json) =>
      GetJobDetailsResponseData(
        id: json["id"] as String?,
        jobRef: json["jobRef"] as String?,
        title: json["title"] as String?,
        description: json["description"] as String?,
        locationText: json["locationText"] as String?,
        serviceDuration: json["serviceDuration"] as String?,
        isFlexibleTime: json["isFlexibleTime"] as bool?,
        budgetPrice: json["budgetPrice"] as num?,
        budgetPeriod: json["budgetPeriod"],
        startDate: json["startDate"] == null
            ? null
            : DateTime.tryParse(json["startDate"].toString()),
        endDate: json["endDate"],
        startTime: json["startTime"] as String?,
        endTime: json["endTime"] as String?,
        frequency: json["frequency"],
        scheduledDays: json["scheduledDays"],
        totalHours: json["totalHours"],
        totalHoursPeriod: json["totalHoursPeriod"],
        status: json["status"] as String?,
        category: json["category"] is Map<String, dynamic>
            ? Category.fromJson(json["category"] as Map<String, dynamic>)
            : null,
        photos: json["photos"] == null
            ? []
            : List<Photo>.from(
                (json["photos"] as List<dynamic>).map(
                  (x) => Photo.fromJson(x as Map<String, dynamic>),
                ),
              ),
        postedBy: json["postedBy"] as String?,
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.tryParse(json["createdAt"].toString()),
        shortTerm: json["shortTerm"] as bool?,
        currency: json["currency"] as String?,
        hasReviewed: json["hasReviewed"] as bool?,
        selectedBidPrice: json["selectedBidPrice"] as num?,
        paymentStatus: json["paymentStatus"] as String?,
        refundReason: json["refundReason"],
        refund: json["refund"],
        myBid: json["myBid"] is Map<String, dynamic>
            ? MyBid.fromJson(json["myBid"] as Map<String, dynamic>)
            : null,
        topBidPrice: json["topBidPrice"] as num?,
        acceptedOfferPrice: json["acceptedOfferPrice"] as num?,
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "jobRef": jobRef,
    "title": title,
    "description": description,
    "locationText": locationText,
    "serviceDuration": serviceDuration,
    "isFlexibleTime": isFlexibleTime,
    "budgetPrice": budgetPrice,
    "budgetPeriod": budgetPeriod,
    "startDate": startDate,
    "endDate": endDate,
    "startTime": startTime,
    "endTime": endTime,
    "frequency": frequency,
    "scheduledDays": scheduledDays,
    "totalHours": totalHours,
    "totalHoursPeriod": totalHoursPeriod,
    "status": status,
    "category": category?.toJson(),
    "photos": photos == null
        ? []
        : List<dynamic>.from(photos!.map((x) => x.toJson())),
    "postedBy": postedBy,
    "createdAt": createdAt?.toIso8601String(),
    "shortTerm": shortTerm,
    "currency": currency,
    "hasReviewed": hasReviewed,
    "selectedBidPrice": selectedBidPrice,
    "paymentStatus": paymentStatus,
    "refundReason": refundReason,
    "refund": refund,
    "myBid": myBid?.toJson(),
    "topBidPrice": topBidPrice,
    "acceptedOfferPrice": acceptedOfferPrice,
  };
}

class Category {
  final String? id;
  final String? name;

  Category({this.id, this.name});

  factory Category.fromJson(Map<String, dynamic> json) =>
      Category(id: json["id"] as String?, name: json["name"] as String?);

  Map<String, dynamic> toJson() => {"id": id, "name": name};
}

class Photo {
  final String? fileUrl;
  final int? sortOrder;

  Photo({this.fileUrl, this.sortOrder});

  factory Photo.fromJson(Map<String, dynamic> json) => Photo(
    fileUrl: json["fileUrl"] as String?,
    sortOrder: json["sortOrder"] as int?,
  );

  Map<String, dynamic> toJson() => {"fileUrl": fileUrl, "sortOrder": sortOrder};
}

class MyBid {
  final String? id;
  final num? price;
  final String? status;

  MyBid({this.id, this.price, this.status});

  factory MyBid.fromJson(Map<String, dynamic> json) => MyBid(
    id: json["id"] as String?,
    price: json["price"] as num?,
    status: json["status"] as String?,
  );

  Map<String, dynamic> toJson() => {"id": id, "price": price, "status": status};
}
