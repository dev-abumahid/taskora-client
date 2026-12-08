class GetAllWarningThreadsResponseData {
  final List<WarningThreadItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetAllWarningThreadsResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetAllWarningThreadsResponseData.fromJson(
    Map<String, dynamic> json,
  ) => GetAllWarningThreadsResponseData(
    items: (json['items'] as List)
        .map((x) => WarningThreadItem.fromJson(x as Map<String, dynamic>))
        .toList(),
    total: json['total'] as int,
    page: json['page'] as int,
    limit: json['limit'] as int,
    totalPages: json['totalPages'] as int,
  );
}

class WarningThreadItem {
  final String id;
  final String reportRef;
  final DateTime suspensionDeadline;
  final bool isClosed;
  final String recipientName;
  final String? recipientAvatarUrl;
  final String? lastMessageBody;
  final DateTime? lastMessageAt;
  final String? lastMessageSenderType;
  final int unreadCount;
  final DateTime createdAt;

  const WarningThreadItem({
    required this.id,
    required this.reportRef,
    required this.suspensionDeadline,
    required this.isClosed,
    required this.recipientName,
    this.recipientAvatarUrl,
    this.lastMessageBody,
    this.lastMessageAt,
    this.lastMessageSenderType,
    this.unreadCount = 0,
    required this.createdAt,
  });

  factory WarningThreadItem.fromJson(Map<String, dynamic> json) =>
      WarningThreadItem(
        id: json['id'] as String,
        reportRef: json['reportRef'] as String,
        suspensionDeadline: DateTime.parse(
          json['suspensionDeadline'] as String,
        ),
        isClosed: json['isClosed'] as bool,
        recipientName: json['recipientName'] as String,
        recipientAvatarUrl: json['recipientAvatarUrl'] is String
            ? json['recipientAvatarUrl'] as String
            : null,
        lastMessageBody: json['lastMessageBody'] as String?,
        lastMessageAt: json['lastMessageAt'] != null
            ? DateTime.parse(json['lastMessageAt'] as String)
            : null,
        lastMessageSenderType: json['lastMessageSenderType'] as String?,
        unreadCount: json['unreadCount'] as int? ?? 0,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  WarningThreadItem copyWith({
    String? id,
    String? reportRef,
    DateTime? suspensionDeadline,
    bool? isClosed,
    String? recipientName,
    String? recipientAvatarUrl,
    String? lastMessageBody,
    DateTime? lastMessageAt,
    String? lastMessageSenderType,
    DateTime? createdAt,
    int? unreadCount,
  }) {
    return WarningThreadItem(
      id: id ?? this.id,
      reportRef: reportRef ?? this.reportRef,
      suspensionDeadline: suspensionDeadline ?? this.suspensionDeadline,
      isClosed: isClosed ?? this.isClosed,
      recipientName: recipientName ?? this.recipientName,
      recipientAvatarUrl: recipientAvatarUrl ?? this.recipientAvatarUrl,
      lastMessageBody: lastMessageBody ?? this.lastMessageBody,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastMessageSenderType:
          lastMessageSenderType ?? this.lastMessageSenderType,
      createdAt: createdAt ?? this.createdAt,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
