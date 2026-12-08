class ProfessionalDetailsAttachment {
  final String url;
  final int sortOrder;

  ProfessionalDetailsAttachment({required this.url, required this.sortOrder});

  factory ProfessionalDetailsAttachment.fromJson(Map<String, dynamic> json) {
    return ProfessionalDetailsAttachment(
      url: json['url'] ?? '',
      sortOrder: json['sortOrder'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {'url': url, 'sortOrder': sortOrder};
}

class ProfessionalDetailsSkillLink {
  final String id;
  final String name;
  final String? categoryId;

  const ProfessionalDetailsSkillLink({
    required this.id,
    required this.name,
    this.categoryId,
  });
}

class GetProfessionalDetailsResponseData {
  final List<String> categoryIds;
  final List<String> categoryNames;
  final List<String> skillIds;
  final List<String> skillNames;
  final List<ProfessionalDetailsSkillLink> skillLinks;
  final String? ratePerHourWeekday;
  final String? ratePerHourWeekend;
  final String? ratePerHourHoliday;
  final String? subscriptionRate1Month;
  final String? subscriptionRate3Months;
  final String? subscriptionRate6Months;
  final String? education;
  final int? yearsOfExperience;
  final String? bio;
  final List<ProfessionalDetailsAttachment> attachments;

  GetProfessionalDetailsResponseData({
    required this.categoryIds,
    required this.categoryNames,
    required this.skillIds,
    required this.skillNames,
    this.skillLinks = const [],
    this.ratePerHourWeekday,
    this.ratePerHourWeekend,
    this.ratePerHourHoliday,
    this.subscriptionRate1Month,
    this.subscriptionRate3Months,
    this.subscriptionRate6Months,
    this.education,
    this.yearsOfExperience,
    this.bio,
    required this.attachments,
  });

  factory GetProfessionalDetailsResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    // API returns categoryLinks[].category.{id, name}
    final categoryLinks = (json['categoryLinks'] as List?) ?? [];
    final categoryIds = categoryLinks
        .map((e) => (e['category']['id'] as Object).toString())
        .toList();
    final categoryNames = categoryLinks
        .map((e) => (e['category']['name'] as Object).toString())
        .toList();

    // API returns skillLinks[].skill.{id, name, categoryId?}
    final rawSkillLinks = (json['skillLinks'] as List?) ?? [];
    final parsedSkillLinks = rawSkillLinks
        .where((e) => e is Map && e['skill'] is Map)
        .map((e) {
          final skill = e['skill'] as Map;
          return ProfessionalDetailsSkillLink(
            id: (skill['id'] as Object).toString(),
            name: (skill['name'] as Object).toString(),
            categoryId: (skill['categoryId'] ?? skill['category_id'])?.toString(),
          );
        })
        .toList();
    final skillIds = parsedSkillLinks.map((s) => s.id).toList();
    final skillNames = parsedSkillLinks.map((s) => s.name).toList();

    // API returns media[] for attachments
    final media = (json['media'] as List?) ?? [];

    return GetProfessionalDetailsResponseData(
      categoryIds: categoryIds,
      categoryNames: categoryNames,
      skillIds: skillIds,
      skillNames: skillNames,
      skillLinks: parsedSkillLinks,
      ratePerHourWeekday: (json['ratePerHourWeekday'] as String?),
      ratePerHourWeekend: (json['ratePerHourWeekend'] as String?),
      ratePerHourHoliday: (json['ratePerHourHoliday'] as String?),
      subscriptionRate1Month: (json['subscriptionRate1Month'] as String?),
      subscriptionRate3Months: (json['subscriptionRate3Months'] as String?),
      subscriptionRate6Months: (json['subscriptionRate6Months'] as String?),
      education: json['education']?.toString(),
      yearsOfExperience: (json['yearsOfExperience'] as num?)?.toInt(),
      bio: json['bio']?.toString(),
      attachments: media
          .map(
            (e) => ProfessionalDetailsAttachment.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}
