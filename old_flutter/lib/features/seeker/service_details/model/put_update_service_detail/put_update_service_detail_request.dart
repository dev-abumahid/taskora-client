class PutUpdateServiceDetailRequest {
  final String id;
  final String title;
  final String description;
  final String categoryId;
  final String locationText;
  final String serviceDuration;
  final String startDate;
  final double? budgetPrice;
  final String? endDate;
  final bool isFlexibleTime;
  final String? startTime;
  final String? endTime;
  final String? frequency;
  final List<String>? scheduledDays;
  final String? totalHours;
  final String? totalHoursPeriod;
  final List<PutUpdateAJobPhoto> photos;

  const PutUpdateServiceDetailRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.locationText,
    required this.serviceDuration,
    required this.startDate,
    this.endDate,
    required this.isFlexibleTime,
    this.budgetPrice,
    this.startTime,
    this.endTime,
    this.frequency,
    this.scheduledDays,
    this.totalHours,
    this.totalHoursPeriod,
    required this.photos,
  });

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'title': title,
      'description': description,
      'categoryId': categoryId,
      'locationText': locationText,
      'serviceDuration': serviceDuration,
      'startDate': startDate,
      'isFlexibleTime': isFlexibleTime,
      'photos': photos.map((x) => x.toJson()).toList(),
    };

    if (budgetPrice != null) data['budgetPrice'] = budgetPrice;
    if (endDate != null) data['endDate'] = endDate;
    if (startTime != null) data['startTime'] = startTime;
    if (endTime != null) data['endTime'] = endTime;
    if (frequency != null) data['frequency'] = frequency;
    if (scheduledDays != null) data['scheduledDays'] = scheduledDays;
    if (totalHours != null) data['totalHours'] = num.tryParse(totalHours!);
    if (totalHoursPeriod != null) data['totalHoursPeriod'] = totalHoursPeriod;

    return data;
  }

  factory PutUpdateServiceDetailRequest.fromJson(Map<String, dynamic> json) {
    return PutUpdateServiceDetailRequest(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      categoryId: json['categoryId'] as String,
      locationText: json['locationText'] as String,
      serviceDuration: json['serviceDuration'] as String,
      budgetPrice: (json['budgetPrice'] as num).toDouble(),
      startDate: json['startDate'] as String,
      endDate: json['endDate'] as String?,
      isFlexibleTime: json['isFlexibleTime'] as bool,
      startTime: json['startTime'] as String?,
      endTime: json['endTime'] as String?,
      frequency: json['frequency'] as String?,
      scheduledDays: json['scheduledDays'] != null
          ? List<String>.from(json['scheduledDays'] as List)
          : null,
      totalHours: json['totalHours']?.toString(),
      totalHoursPeriod: json['totalHoursPeriod'] as String?,
      photos: (json['photos'] as List)
          .map((x) => PutUpdateAJobPhoto.fromJson(x as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PutUpdateAJobPhoto {
  final String fileUrl;
  final int sortOrder;

  const PutUpdateAJobPhoto({required this.fileUrl, required this.sortOrder});

  Map<String, dynamic> toJson() => {'fileUrl': fileUrl, 'sortOrder': sortOrder};

  factory PutUpdateAJobPhoto.fromJson(Map<String, dynamic> json) {
    return PutUpdateAJobPhoto(
      fileUrl: json['fileUrl'] as String,
      sortOrder: json['sortOrder'] as int,
    );
  }
}
