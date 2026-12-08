class AdminCategorySkill {
  final String id;
  final String name;
  final String categoryId;
  final String? createdAt;
  final String? updatedAt;

  const AdminCategorySkill({
    required this.id,
    required this.name,
    required this.categoryId,
    this.createdAt,
    this.updatedAt,
  });

  factory AdminCategorySkill.fromJson(Map<String, dynamic> json) {
    return AdminCategorySkill(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      categoryId: (json['categoryId'] ?? json['category_id'] ?? '').toString(),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
    );
  }
}

class AdminCategoryItem {
  final String id;
  final String name;
  final String? iconUrl;
  final String? bannerUrl;
  final String? mcc;
  final List<String> marketingServiceList;
  final List<String> skills;
  final String? cover;
  final String? subCover;
  final String? createdAt;
  final String? updatedAt;

  const AdminCategoryItem({
    required this.id,
    required this.name,
    this.iconUrl,
    this.bannerUrl,
    this.mcc,
    this.marketingServiceList = const [],
    this.skills = const [],
    this.cover,
    this.subCover,
    this.createdAt,
    this.updatedAt,
  });

  factory AdminCategoryItem.fromJson(Map<String, dynamic> json) {
    List<String> parseList(dynamic val) {
      if (val is List) {
        return val
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
      } else if (val is String && val.trim().isNotEmpty) {
        return val
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return [];
    }

    return AdminCategoryItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      iconUrl: json['icon_url'] as String?,
      bannerUrl: json['banner_url'] as String?,
      mcc: json['mcc']?.toString(),
      marketingServiceList: parseList(json['marketing_service_list']),
      skills: parseList(json['skills']),
      cover: json['cover'] as String?,
      subCover: json['subCover'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }
}

class AdminCategoryListResponse {
  final List<AdminCategoryItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final bool hasMore;
  final bool hasExactTotal;

  const AdminCategoryListResponse({
    required this.items,
    required this.total,
    this.page = 1,
    this.limit = 10,
    this.totalPages = 1,
    this.hasMore = false,
    this.hasExactTotal = false,
  });

  factory AdminCategoryListResponse.fromResponse(
    dynamic data, {
    int page = 1,
    int limit = 10,
  }) {
    if (data is List) {
      final list = data
          .map((e) => AdminCategoryItem.fromJson(e as Map<String, dynamic>))
          .toList();
      final hasMore = list.length >= limit;
      return AdminCategoryListResponse(
        items: list,
        total: list.length,
        page: page,
        limit: limit,
        totalPages: hasMore ? page + 1 : page,
        hasMore: hasMore,
        hasExactTotal: false,
      );
    } else if (data is Map<String, dynamic>) {
      final dynamic rawItems =
          data['items'] ?? data['data'] ?? data['categories'] ?? [];
      final list = (rawItems is List)
          ? rawItems
              .map((e) => AdminCategoryItem.fromJson(e as Map<String, dynamic>))
              .toList()
          : <AdminCategoryItem>[];
      final hasServerTotal = data['total'] != null;
      final total = (data['total'] as num?)?.toInt() ?? list.length;
      final parsedPage = (data['page'] as num?)?.toInt() ?? page;
      final parsedLimit = (data['limit'] as num?)?.toInt() ?? limit;
      final totalPages = (data['totalPages'] as num?)?.toInt() ??
          (total / parsedLimit).ceil().clamp(1, 9999);
      final hasMore = data['totalPages'] != null
          ? parsedPage < totalPages
          : (hasServerTotal
                ? parsedPage * parsedLimit < total
                : list.length >= parsedLimit);

      return AdminCategoryListResponse(
        items: list,
        total: total,
        page: parsedPage,
        limit: parsedLimit,
        totalPages: totalPages,
        hasMore: hasMore,
        hasExactTotal: hasServerTotal,
      );
    }
    return const AdminCategoryListResponse(items: [], total: 0);
  }
}

class AdminCategoryRequest {
  final String name;
  final List<String> services;
  final List<String> skills;
  final String? mcc;
  final String? iconUrl;
  final String? bannerUrl;
  final String? cover;
  final String? subCover;

  const AdminCategoryRequest({
    required this.name,
    this.services = const [],
    this.skills = const [],
    this.mcc,
    this.iconUrl,
    this.bannerUrl,
    this.cover,
    this.subCover,
  });

  Map<String, dynamic> toJson({bool includeSkills = true}) {
    final map = <String, dynamic>{
      'name': name.trim(),
      'marketing_service_list':
          services.map((s) => s.trim()).where((s) => s.isNotEmpty).join('\n'),
    };
    if (includeSkills) {
      map['skills'] =
          skills.map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }
    if (mcc != null && mcc!.trim().isNotEmpty) {
      map['mcc'] = mcc!.trim();
    }
    if (iconUrl != null && iconUrl!.trim().isNotEmpty) {
      map['icon_url'] = iconUrl!.trim();
    }
    if (bannerUrl != null && bannerUrl!.trim().isNotEmpty) {
      map['banner_url'] = bannerUrl!.trim();
    }
    if (cover != null && cover!.trim().isNotEmpty) {
      map['cover'] = cover!.trim();
    }
    if (subCover != null && subCover!.trim().isNotEmpty) {
      map['subCover'] = subCover!.trim();
    }
    return map;
  }

  /// Payload for `POST /api/categories` (`skills` as `string[]`).
  Map<String, dynamic> toCreateJson() => toJson(includeSkills: true);

  /// Payload for `PUT / PATCH /api/categories/:id` (`skills` omitted).
  Map<String, dynamic> toUpdateJson() => toJson(includeSkills: false);
}
