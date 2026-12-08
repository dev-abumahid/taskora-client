class ProviderModel {
  final String id;
  final String name;
  final String? avatarUrl;
  final String? state;
  final double? ratePerHourWeekday;
  final List<String> skills;
  final double avgRating;
  final List<String> categories;
  final double? jobSuccessRate;
  final bool isFavourite;

  ProviderModel({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.state,
    this.ratePerHourWeekday,
    required this.skills,
    required this.avgRating,
    required this.categories,
    this.jobSuccessRate,
    required this.isFavourite,
  });

  ProviderModel copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    String? state,
    double? ratePerHourWeekday,
    List<String>? skills,
    double? avgRating,
    List<String>? categories,
    double? jobSuccessRate,
    bool? isFavourite,
  }) {
    return ProviderModel(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      state: state ?? this.state,
      ratePerHourWeekday: ratePerHourWeekday ?? this.ratePerHourWeekday,
      skills: skills ?? this.skills,
      avgRating: avgRating ?? this.avgRating,
      categories: categories ?? this.categories,
      jobSuccessRate: jobSuccessRate ?? this.jobSuccessRate,
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    // `name` can be a String or a nested object
    String parsedName = '';
    final rawName = json['name'];
    if (rawName is String) {
      parsedName = rawName;
    } else if (rawName is Map) {
      parsedName =
          rawName['en']?.toString() ??
          rawName['full']?.toString() ??
          rawName['first']?.toString() ??
          rawName.values.firstOrNull?.toString() ??
          '';
    }

    // `avatarUrl` can be a String or a nested object
    String? parsedAvatar;
    final rawAvatar = json['avatarUrl'];
    if (rawAvatar is String) {
      parsedAvatar = rawAvatar.isNotEmpty ? rawAvatar : null;
    } else if (rawAvatar is Map) {
      parsedAvatar =
          rawAvatar['url']?.toString() ??
          rawAvatar.values.firstOrNull?.toString();
    }

    // `jobSuccessRate` can be a num or null/object
    double? parsedJobSuccess;
    final rawRate = json['jobSuccessRate'];
    if (rawRate is num) {
      parsedJobSuccess = rawRate.toDouble();
    } else if (rawRate is Map) {
      parsedJobSuccess = (rawRate['value'] as num?)?.toDouble();
    }

    return ProviderModel(
      id: json['id']?.toString() ?? '',
      name: parsedName,
      avatarUrl: parsedAvatar,
      state: json['state']?.toString(),
      ratePerHourWeekday: (json['ratePerHourWeekday'] as num?)?.toDouble(),
      skills:
          (json['skills'] as List?)?.map((e) => e.toString()).toList() ?? [],
      avgRating:
          double.tryParse(json['avgRating']?.toString() ?? '') ??
          (json['avgRating'] as num?)?.toDouble() ??
          0.0,
      categories:
          (json['categories'] as List?)?.map((e) => e.toString()).toList() ??
          [],
      jobSuccessRate: parsedJobSuccess,
      isFavourite: json['isFavourite'] as bool? ?? false,
    );
  }
}
