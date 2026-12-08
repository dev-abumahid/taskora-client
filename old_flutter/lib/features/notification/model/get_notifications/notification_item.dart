class NotificationResponseData {
  final List<NotificationItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const NotificationResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory NotificationResponseData.fromJson(Map<String, dynamic> json) {
    return NotificationResponseData(
      items: (json['items'] as List<dynamic>)
          .map(
            (item) => NotificationItem.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      totalPages: json['totalPages'] as int,
    );
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic>? data;
  final String? readAt;
  final String? sentAt;
  final String? createdAt;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.data,
    this.readAt,
    this.sentAt,
    this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? json['message'] as String? ?? '',
      type: json['type'] as String? ?? '',
      data: json['data'] as Map<String, dynamic>?,
      readAt: json['readAt'] as String?,
      sentAt: json['sentAt'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }
}
