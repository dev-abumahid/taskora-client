import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class ProvidersBrowseResponse {
  final bool success;
  final int statusCode;
  final String message;
  final ProvidersBrowseData data;
  final String timestamp;

  const ProvidersBrowseResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  factory ProvidersBrowseResponse.fromJson(Map<String, dynamic> json) {
    return ProvidersBrowseResponse(
      success: json['success'] as bool? ?? false,
      statusCode: json['statusCode'] as int? ?? 200,
      message: json['message'] as String? ?? '',
      data: ProvidersBrowseData.fromJson(
        json['data'] as Map<String, dynamic>? ?? {},
      ),
      timestamp: json['timestamp'] as String? ?? '',
    );
  }
}

class ProvidersBrowseData {
  final List<ProviderBrowseItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const ProvidersBrowseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory ProvidersBrowseData.fromJson(Map<String, dynamic> json) {
    return ProvidersBrowseData(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => ProviderBrowseItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? AppConstants.defaultLimitSize,
      totalPages: json['totalPages'] as int? ?? 1,
    );
  }
}

class ProviderBrowseItem {
  final String id;
  final String name;
  final String? avatarUrl;
  final String? state;
  final int? ratePerHourWeekday;
  final List<String> skills;
  final String? avgRating;
  final String? jobSuccessRate;
  final String? category;

  const ProviderBrowseItem({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.state,
    this.ratePerHourWeekday,
    this.skills = const [],
    this.avgRating,
    this.jobSuccessRate,
    this.category,
  });

  factory ProviderBrowseItem.fromJson(Map<String, dynamic> json) {
    return ProviderBrowseItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      state: json['state'] as String?,
      ratePerHourWeekday: json['ratePerHourWeekday'] as int?,
      skills: (json['skills'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      avgRating: json['avgRating'] as String?,
      jobSuccessRate: json['jobSuccessRate'] as String?,
      category: json['category'] as String?,
    );
  }
}
