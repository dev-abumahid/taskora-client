class GetBidNotificationResponseData {
  final List<BidNotificationItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetBidNotificationResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetBidNotificationResponseData.fromJson(Map<String, dynamic> json) {
    return GetBidNotificationResponseData(
      items: (json['items'] as List<dynamic>)
          .map(
            (item) =>
                BidNotificationItem.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      totalPages: json['totalPages'] as int,
    );
  }
}

class BidNotificationItem {
  final String id;
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic>? data;
  final String? sentAt;
  final String? createdAt;

  const BidNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.data,
    this.sentAt,
    this.createdAt,
  });

  factory BidNotificationItem.fromJson(Map<String, dynamic> json) {
    return BidNotificationItem(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? json['message'] as String? ?? '',
      type: json['type'] as String? ?? '',
      data: json['data'] as Map<String, dynamic>?,
      sentAt: json['sentAt'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }
}
