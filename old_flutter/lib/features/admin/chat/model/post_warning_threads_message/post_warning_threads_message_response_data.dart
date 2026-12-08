class PostWarningThreadsMessageResponseData {
  final String id;
  final String senderType;
  final String senderName;
  final dynamic senderAvatarUrl;
  final String body;
  final List<String>? attachments;
  final String createdAt;

  const PostWarningThreadsMessageResponseData({
    required this.id,
    required this.senderType,
    required this.senderName,
    this.senderAvatarUrl,
    required this.body,
    this.attachments,
    required this.createdAt,
  });

  factory PostWarningThreadsMessageResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return PostWarningThreadsMessageResponseData(
      id: json['id'] as String? ?? '',
      senderType: json['senderType'] as String? ?? 'admin',
      senderName: json['senderName'] as String? ?? '',
      senderAvatarUrl: json['senderAvatarUrl'],
      body: json['body'] as String? ?? '',
      attachments: json['attachments'] != null
          ? (json['attachments'] as List).map((e) => e as String).toList()
          : null,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}
