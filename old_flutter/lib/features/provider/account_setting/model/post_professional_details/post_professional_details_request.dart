class ProfessionalDetailsAttachmentRequest {
  final String url;
  final int sortOrder;

  ProfessionalDetailsAttachmentRequest({
    required this.url,
    required this.sortOrder,
  });

  Map<String, dynamic> toJson() => {'url': url, 'sortOrder': sortOrder};
}

class PostProfessionalDetailsRequest {
  final List<String>? categoryIds;
  final List<String>? skillIds;
  final double? ratePerHourWeekday;
  final double? ratePerHourWeekend;
  final double? ratePerHourHoliday;
  final double? subscriptionRate1Month;
  final double? subscriptionRate3Months;
  final double? subscriptionRate6Months;
  final String? education;
  final int? yearsOfExperience;
  final String? bio;
  final List<ProfessionalDetailsAttachmentRequest>? attachments;

  PostProfessionalDetailsRequest({
    this.categoryIds,
    this.skillIds,
    this.ratePerHourWeekday,
    this.ratePerHourWeekend,
    this.ratePerHourHoliday,
    this.subscriptionRate1Month,
    this.subscriptionRate3Months,
    this.subscriptionRate6Months,
    this.education,
    this.yearsOfExperience,
    this.bio,
    this.attachments,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (categoryIds != null) map['categoryIds'] = categoryIds;
    if (skillIds != null) map['skillIds'] = skillIds;
    if (ratePerHourWeekday != null) {
      map['ratePerHourWeekday'] = ratePerHourWeekday;
    }
    if (ratePerHourWeekend != null) {
      map['ratePerHourWeekend'] = ratePerHourWeekend;
    }
    if (ratePerHourHoliday != null) {
      map['ratePerHourHoliday'] = ratePerHourHoliday;
    }
    if (subscriptionRate1Month != null) {
      map['subscriptionRate1Month'] = subscriptionRate1Month;
    }
    if (subscriptionRate3Months != null) {
      map['subscriptionRate3Months'] = subscriptionRate3Months;
    }
    if (subscriptionRate6Months != null) {
      map['subscriptionRate6Months'] = subscriptionRate6Months;
    }
    if (education != null) map['education'] = education;
    if (yearsOfExperience != null) {
      map['yearsOfExperience'] = yearsOfExperience;
    }
    if (bio != null) map['bio'] = bio;
    if (attachments != null) {
      map['attachments'] = attachments!.map((a) => a.toJson()).toList();
    }
    return map;
  }
}
