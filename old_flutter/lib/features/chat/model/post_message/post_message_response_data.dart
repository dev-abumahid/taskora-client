import 'package:service_marketplace_au_frontend/features/chat/model/post_message/post_message_request.dart';

class JobPreview {
  final String id;
  final String title;
  final dynamic budgetPrice;
  final dynamic locationText;
  final dynamic category;

  const JobPreview({
    required this.id,
    required this.title,
    required this.budgetPrice,
    required this.locationText,
    required this.category,
  });

  factory JobPreview.fromJson(Map<String, dynamic> json) {
    return JobPreview(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      budgetPrice: json['budgetPrice'],
      locationText: json['locationText'],
      category: json['category'],
    );
  }
}

class PostMessageResponseData {
  final String id;
  final String senderId;
  final String senderName;
  final String senderAvatarUrl;
  final String body;
  final bool isRead;
  final List<PostMessageAttachment>? attachments;
  final JobPreview? jobPreview;
  final String createdAt;

  const PostMessageResponseData({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderAvatarUrl,
    required this.body,
    required this.isRead,
    required this.jobPreview,
    this.attachments,
    required this.createdAt,
  });

  factory PostMessageResponseData.fromJson(Map<String, dynamic> json) {
    return PostMessageResponseData(
      id: json['id'] as String? ?? '',
      senderId: json['senderId'] as String? ?? '',
      senderName: json['senderName'] as String? ?? '',
      senderAvatarUrl: json['senderAvatarUrl'] as String? ?? '',
      body: json['body'] as String? ?? '',
      isRead: json['isRead'] as bool? ?? false,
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
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}
