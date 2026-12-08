import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetSupportTicketMessagesResponseData {
  final List<SupportTicketMessageItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetSupportTicketMessagesResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetSupportTicketMessagesResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetSupportTicketMessagesResponseData(
      items: (json['items'] as List<dynamic>)
          .map(
            (item) =>
                SupportTicketMessageItem.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? AppConstants.defaultLimitSize,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }
}

class SupportTicketMessageItem {
  final String id;
  final String senderType;
  final String senderName;
  final String? senderAvatarUrl;
  final String body;
  final List<String>? attachments;
  final DateTime createdAt;

  const SupportTicketMessageItem({
    required this.id,
    required this.senderType,
    required this.senderName,
    this.senderAvatarUrl,
    required this.body,
    this.attachments,
    required this.createdAt,
  });

  factory SupportTicketMessageItem.fromJson(Map<String, dynamic> json) {
    return SupportTicketMessageItem(
      id: json['id'] as String,
      senderType: json['senderType'] as String? ?? 'admin',
      senderName: json['senderName'] as String? ?? '',
      senderAvatarUrl: json['senderAvatarUrl'] is String
          ? json['senderAvatarUrl'] as String
          : null,
      body: json['body'] as String? ?? '',

      // 🟢 FIXED: Safely maps the list items to dynamic String values
      attachments: json['attachments'] != null
          ? (json['attachments'] as List<dynamic>)
                .map((e) => e.toString())
                .toList()
          : null,

      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
