class GetAllSupportTicketsResponseData {
  final List<SupportTicketItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetAllSupportTicketsResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetAllSupportTicketsResponseData.fromJson(
    Map<String, dynamic> json,
  ) => GetAllSupportTicketsResponseData(
    items: (json['items'] as List)
        .map((x) => SupportTicketItem.fromJson(x as Map<String, dynamic>))
        .toList(),
    total: json['total'] as int,
    page: json['page'] as int,
    limit: json['limit'] as int,
    totalPages: json['totalPages'] as int,
  );
}

class SupportTicketItem {
  final String id;
  final String subject;
  final String senderName;
  final String? senderAvatarUrl;
  final String? lastMessageBody;
  final DateTime? lastMessageAt;
  final String lastMessageSenderType;
  final int? unreadCount;
  final DateTime createdAt;

  const SupportTicketItem({
    required this.id,
    required this.subject,
    required this.senderName,
    this.senderAvatarUrl,
    this.lastMessageBody,
    this.lastMessageAt,
    required this.lastMessageSenderType,
    this.unreadCount = 0,
    required this.createdAt,
  });

  SupportTicketItem copyWith({
    String? id,
    String? subject,
    String? senderName,
    String? senderAvatarUrl,
    String? lastMessageBody,
    DateTime? lastMessageAt,
    String? lastMessageSenderType,
    int? unreadCount,
    DateTime? createdAt,
  }) {
    return SupportTicketItem(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      senderName: senderName ?? this.senderName,
      senderAvatarUrl: senderAvatarUrl ?? this.senderAvatarUrl,
      lastMessageBody: lastMessageBody ?? this.lastMessageBody,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastMessageSenderType:
          lastMessageSenderType ?? this.lastMessageSenderType,
      unreadCount: unreadCount ?? this.unreadCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory SupportTicketItem.fromJson(Map<String, dynamic> json) =>
      SupportTicketItem(
        id: json['id'] as String,
        subject: json['subject'] as String,
        senderName: json['senderName'] as String,
        senderAvatarUrl: json['senderAvatarUrl'] is String
            ? json['senderAvatarUrl'] as String
            : null,
        lastMessageBody: json['lastMessageBody'] as String?,
        lastMessageAt: json['lastMessageAt'] != null
            ? DateTime.parse(json['lastMessageAt'] as String)
            : null,
        lastMessageSenderType: json['lastMessageSenderType'] as String,
        unreadCount: json['unreadCount'] as int?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
