import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class CategoryItemModel {
  final String id;
  final String name;
  final String label;
  final String value;
  final String level;
  final String? icon;
  final String? image;
  final String? iconUrl;
  final String? bannerUrl;
  final String? marketingServiceList;

  CategoryItemModel({
    String? id,
    String? name,
    String? label,
    required this.value,
    required this.level,
    this.icon,
    this.image,
    String? iconUrl,
    String? bannerUrl,
    this.marketingServiceList,
  })  : id = id ?? value,
        name = name ?? (label ?? level),
        label = label ?? (name ?? level),
        iconUrl = iconUrl ?? icon,
        bannerUrl = bannerUrl ?? image;

  factory CategoryItemModel.fromJson(Map<String, dynamic> json) {
    final rawId = (json['id'] ?? json['value'] ?? '').toString();
    final rawName =
        (json['name'] ?? json['label'] ?? json['level'] ?? '').toString();
    final rawIcon =
        (json['icon_url'] ?? json['iconUrl'] ?? json['icon']) as String?;
    final rawBanner = (json['banner_url'] ??
        json['bannerUrl'] ??
        json['banner'] ??
        json['image'] ??
        json['imageUrl']) as String?;
    final rawMarketingObj = json['marketing_service_list'];
    final String? rawMarketing = (rawMarketingObj is List)
        ? rawMarketingObj
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .join(', ')
        : rawMarketingObj?.toString();

    return CategoryItemModel(
      id: rawId,
      name: rawName,
      label: rawName,
      value: rawId,
      level: rawName,
      icon: rawIcon,
      image: rawBanner,
      iconUrl: rawIcon,
      bannerUrl: rawBanner,
      marketingServiceList: rawMarketing,
    );
  }
}

class CategoryResponse {
  final List<CategoryItemModel> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  CategoryResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory CategoryResponse.fromJson(dynamic json) {
    if (json is List) {
      final items = json
          .map((e) => CategoryItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return CategoryResponse(
        items: items,
        total: items.length,
        page: 1,
        limit: items.length,
        totalPages: items.length >= 30 ? 999 : 1,
      );
    }

    final map = json is Map<String, dynamic> ? json : <String, dynamic>{};
    var itemsList = (map['items'] ?? map['data']) as List? ?? [];
    List<CategoryItemModel> items = itemsList
        .map((e) => CategoryItemModel.fromJson(e as Map<String, dynamic>))
        .toList();

    final total = (map['total'] as int?) ?? items.length;
    final limit = (map['limit'] as int?) ?? AppConstants.defaultLimitSize;
    final totalPages = (map['totalPages'] as int?) ??
        ((limit > 0 && total > 0)
            ? (total / limit).ceil()
            : (items.length >= 30 ? 999 : 1));

    return CategoryResponse(
      items: items,
      total: total,
      page: map['page'] ?? 1,
      limit: limit,
      totalPages: totalPages,
    );
  }
}
