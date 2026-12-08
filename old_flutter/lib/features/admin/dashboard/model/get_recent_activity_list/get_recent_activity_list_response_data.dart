class RecentActivityItem {
  final String actorName;
  final String? actorAvatarUrl;
  final String? action;
  final DateTime createdAt;

  RecentActivityItem({
    required this.actorName,
    this.actorAvatarUrl,
    this.action,
    required this.createdAt,
  });

  factory RecentActivityItem.fromJson(Map<String, dynamic> json) {
    return RecentActivityItem(
      actorName: json['actorName'] as String,
      actorAvatarUrl: json['actorAvatarUrl'] as String?,
      action: json['action'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class GetRecentActivityListResponseData {
  final List<RecentActivityItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  GetRecentActivityListResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetRecentActivityListResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetRecentActivityListResponseData(
      items: (json['items'] as List)
          .map((i) => RecentActivityItem.fromJson(i as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      totalPages: json['totalPages'] as int,
    );
  }
}
