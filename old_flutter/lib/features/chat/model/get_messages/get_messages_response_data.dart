import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_message/post_message_request.dart';

class GetMessagesResponseData {
  // This now represents messages within a single conversation
  final List<Message> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetMessagesResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetMessagesResponseData.fromJson(Map<String, dynamic> json) =>
      GetMessagesResponseData(
        items:
            (json['items'] as List?)
                ?.map((x) => Message.fromJson(x as Map<String, dynamic>))
                .toList() ??
            [],
        total: json['total'] as int? ?? 0,
        page: json['page'] as int? ?? 1,
        limit: json['limit'] as int? ?? AppConstants.defaultLimitSize,
        totalPages: json['totalPages'] as int? ?? 1,
      );
}

class Message {
  // Represents an individual message in a conversation
  final String id;
  final String body;
  final DateTime createdAt;
  final String senderId;
  final String senderName;
  final String? senderAvatarUrl;
  final bool? isRead;
  final JobPreview? jobPreview;
  final List<PostMessageAttachment>? attachments;

  const Message({
    required this.id,
    required this.body,
    required this.createdAt,
    required this.senderId,
    required this.senderName,
    this.senderAvatarUrl,
    this.isRead,
    this.jobPreview,
    this.attachments,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String? ?? '',
      body: json['body'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      senderId: json['senderId'] as String? ?? '',
      senderName: json['senderName'] as String? ?? '',
      senderAvatarUrl: json['senderAvatarUrl'] as String?,
      isRead: json['isRead'] as bool?,
      jobPreview: json['jobPreview'] != null
          ? JobPreview.fromJson(json['jobPreview'] as Map<String, dynamic>)
          : null,
      attachments: json['attachments'] != null
          ? (json['attachments'] as List)
                .map(
                  (e) =>
                      PostMessageAttachment.fromJson(e as Map<String, dynamic>),
                )
                .toList()
          : null,
    );
  }
}

class JobPreview {
  final String id;
  final String title;
  final double budgetPrice;
  final String locationText;
  final JobCategory category;

  const JobPreview({
    required this.id,
    required this.title,
    required this.budgetPrice,
    required this.locationText,
    required this.category,
  });

  factory JobPreview.fromJson(Map<String, dynamic> json) => JobPreview(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? '',
    budgetPrice: (json['budgetPrice'] ?? 0).toDouble(),
    locationText: json['locationText'] as String? ?? '',
    category: JobCategory.fromJson(json['category'] as Map<String, dynamic>),
  );
}

class JobCategory {
  final String id;
  final String name;

  const JobCategory({required this.id, required this.name});

  factory JobCategory.fromJson(Map<String, dynamic> json) => JobCategory(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
  );
}
