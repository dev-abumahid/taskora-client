import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetWarningThreadsMessageResponseData {
  final List<WarningThreadMessageItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetWarningThreadsMessageResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetWarningThreadsMessageResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetWarningThreadsMessageResponseData(
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (item) => WarningThreadMessageItem.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList() ??
          const <WarningThreadMessageItem>[],
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? AppConstants.defaultLimitSize,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }
}

class WarningThreadMessageItem {
  final String id;
  final String senderType;
  final String senderName;
  final String? senderAvatarUrl;
  final String body;
  final List<String>? attachments;
  final DateTime createdAt;

  const WarningThreadMessageItem({
    required this.id,
    required this.senderType,
    required this.senderName,
    this.senderAvatarUrl,
    required this.body,
    this.attachments,
    required this.createdAt,
  });

  factory WarningThreadMessageItem.fromJson(Map<String, dynamic> json) {
    return WarningThreadMessageItem(
      id: json['id'] as String? ?? '',
      senderType: json['senderType'] as String? ?? 'admin',
      senderName: json['senderName'] as String? ?? '',
      senderAvatarUrl: json['senderAvatarUrl'] is String
          ? json['senderAvatarUrl'] as String
          : null,
      body: json['body'] as String? ?? '',
      // FIXED HERE: Safely converts JSArray/List<dynamic> elements to String array
      attachments: json['attachments'] != null
          ? List<String>.from(json['attachments'] as Iterable)
          : null,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
