class JobPhotoRequest {
  final String fileUrl;
  final int sortOrder;

  /// Original file name — display-only, not sent to the backend.
  final String? fileName;

  /// Raw bytes for instant local preview — display-only, not serialised.
  final List<int>? previewBytes;

  const JobPhotoRequest({
    required this.fileUrl,
    required this.sortOrder,
    this.fileName,
    this.previewBytes,
  });

  Map<String, dynamic> toJson() => {'fileUrl': fileUrl, 'sortOrder': sortOrder};
}

class CreateJobRequest {
  final String title;
  final String description;
  final String categoryId;
  final String locationText;
  final String serviceDuration;
  final String startDate;
  final String? endDate;
  final bool isFlexibleTime;
  final String? startTime;
  final String? endTime;
  final String? frequency;
  final List<String> scheduledDays;
  final double budgetPrice;
  final String? budgetPeriod;
  final double? totalHours;
  final String? totalHoursPeriod;
  final List<JobPhotoRequest> photos;

  const CreateJobRequest({
    required this.title,
    required this.description,
    required this.categoryId,
    required this.locationText,
    required this.serviceDuration,
    required this.startDate,
    this.endDate,
    this.isFlexibleTime = false,
    this.startTime,
    this.endTime,
    this.frequency,
    this.scheduledDays = const [],
    required this.budgetPrice,
    this.budgetPeriod,
    this.totalHours,
    this.totalHoursPeriod,
    this.photos = const [],
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'title': title,
      'description': description,
      'categoryId': categoryId,
      'locationText': locationText,
      'serviceDuration': serviceDuration,
      'startDate': startDate,
      'isFlexibleTime': isFlexibleTime,
      'budgetPrice': budgetPrice,
      'photos': photos.map((p) => p.toJson()).toList(),
    };
    if (budgetPeriod != null) map['budgetPeriod'] = budgetPeriod;
    if (endDate != null) map['endDate'] = endDate;
    if (startTime != null) map['startTime'] = startTime;
    if (endTime != null) map['endTime'] = endTime;
    if (frequency != null) map['frequency'] = frequency;
    if (scheduledDays.isNotEmpty) map['scheduledDays'] = scheduledDays;
    if (totalHours != null) map['totalHours'] = totalHours;
    if (totalHoursPeriod != null) map['totalHoursPeriod'] = totalHoursPeriod;
    return map;
  }
}
