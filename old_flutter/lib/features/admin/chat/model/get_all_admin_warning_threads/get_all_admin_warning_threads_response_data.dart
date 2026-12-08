class GetAllAdminWarningThreadsResponseData {
  final List<AdminWarningThreadItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetAllAdminWarningThreadsResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetAllAdminWarningThreadsResponseData.fromJson(
    Map<String, dynamic> json,
  ) => GetAllAdminWarningThreadsResponseData(
    items: (json['items'] as List)
        .map((x) => AdminWarningThreadItem.fromJson(x as Map<String, dynamic>))
        .toList(),
    total: json['total'] as int,
    page: json['page'] as int,
    limit: json['limit'] as int,
    totalPages: json['totalPages'] as int,
  );
}

class AdminWarningThreadItem {
  final String threadId;
  final String reportRef;
  final String recipientName;
  final String? recipientAvatarUrl;
  final String lastUserMessageSnippet;
  final DateTime lastUserMessageAt;
  final int? unreadCount;
  final bool isClosed;

  const AdminWarningThreadItem({
    required this.threadId,
    required this.reportRef,
    required this.recipientName,
    this.recipientAvatarUrl,
    required this.lastUserMessageSnippet,
    required this.lastUserMessageAt,
    this.unreadCount = 0,
    required this.isClosed,
  });

  factory AdminWarningThreadItem.fromJson(Map<String, dynamic> json) =>
      AdminWarningThreadItem(
        threadId: json['threadId'] as String,
        reportRef: json['reportRef'] as String,
        recipientName: json['recipientName'] as String,
        recipientAvatarUrl: json['recipientAvatarUrl'] is String
            ? json['recipientAvatarUrl'] as String
            : null,
        lastUserMessageSnippet: json['lastUserMessageSnippet'] as String,
        lastUserMessageAt: DateTime.parse(json['lastUserMessageAt'] as String),
        unreadCount: json['unreadCount'] as int?,
        isClosed: json['isClosed'] as bool,
      );
}
