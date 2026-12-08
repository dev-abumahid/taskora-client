class CategoryDetailModel {
  final String id;
  final String name;
  final List<String> marketingServiceList;
  final String? iconUrl;
  final String? bannerUrl;
  final String? mcc;
  final List<String> skills;
  final String? cover;
  final String? subCover;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CategoryDetailModel({
    required this.id,
    required this.name,
    this.marketingServiceList = const [],
    this.iconUrl,
    this.bannerUrl,
    this.mcc,
    this.skills = const [],
    this.cover,
    this.subCover,
    this.createdAt,
    this.updatedAt,
  });

  factory CategoryDetailModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;

    // Safely parse marketing_service_list (can be List or String)
    final rawServices = data['marketing_service_list'];
    final List<String> parsedServices = [];
    if (rawServices is List) {
      parsedServices.addAll(
        rawServices
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty),
      );
    } else if (rawServices is String) {
      parsedServices.addAll(
        rawServices
            .split(RegExp(r'[\n\r]+'))
            .map((e) => e.trim().replaceAll(RegExp(r'^[-•*]\s*'), ''))
            .where((e) => e.isNotEmpty),
      );
    }

    // Safely parse skills (List or String)
    final rawSkills = data['skills'];
    final List<String> parsedSkills = [];
    if (rawSkills is List) {
      parsedSkills.addAll(
        rawSkills
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty),
      );
    } else if (rawSkills is String) {
      parsedSkills.addAll(
        rawSkills
            .split(RegExp(r'[\n\r,]+'))
            .map((e) => e.trim().replaceAll(RegExp(r'^[-•*]\s*'), ''))
            .where((e) => e.isNotEmpty),
      );
    }

    return CategoryDetailModel(
      id: data['id']?.toString() ?? '',
      name: (data['name'] ?? data['label'])?.toString() ?? '',
      marketingServiceList: parsedServices,
      iconUrl: data['icon_url']?.toString(),
      bannerUrl: data['banner_url']?.toString(),
      mcc: data['mcc']?.toString(),
      skills: parsedSkills,
      cover: data['cover']?.toString(),
      subCover: data['subCover']?.toString(),
      createdAt: data['createdAt'] != null
          ? DateTime.tryParse(data['createdAt'].toString())
          : null,
      updatedAt: data['updatedAt'] != null
          ? DateTime.tryParse(data['updatedAt'].toString())
          : null,
    );
  }
}
