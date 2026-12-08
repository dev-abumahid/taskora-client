import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetFavouriteProviderResponseData {
  final List<ProviderItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetFavouriteProviderResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetFavouriteProviderResponseData.fromJson(Map<String, dynamic> json) {
    return GetFavouriteProviderResponseData(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => ProviderItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? AppConstants.defaultLimitSize,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }
}

class ProviderItem {
  final String id;
  final String name;
  final String avatarUrl;
  final String state;
  final double? ratePerHourWeekday;
  final List<String> skills;
  final double? avgRating;
  final List<String> categories;
  final double? jobSuccessRate;
  final bool isFavourite;

  const ProviderItem({
    required this.id,
    required this.name,
    required this.avatarUrl,
    required this.state,
    this.ratePerHourWeekday,
    required this.skills,
    required this.avgRating,
    required this.categories,
    required this.jobSuccessRate,
    required this.isFavourite,
  });

  factory ProviderItem.fromJson(Map<String, dynamic> json) {
    // avgRating can come as num or String (e.g. "0")
    double? parseDouble(dynamic v) {
      if (v == null) return v;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    return ProviderItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      state: json['state'] as String? ?? '',
      ratePerHourWeekday: parseDouble(json['ratePerHourWeekday']),
      skills:
          (json['skills'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      avgRating: parseDouble(json['avgRating']),
      categories:
          (json['categories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      jobSuccessRate: parseDouble(json['jobSuccessRate']),
      isFavourite: json['isFavourite'] as bool? ?? false,
    );
  }

  static List<ProviderItem> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((item) => ProviderItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
