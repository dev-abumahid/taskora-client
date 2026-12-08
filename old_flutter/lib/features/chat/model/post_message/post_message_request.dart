class PostMessageRequest {
  final String conversationID;
  final String body;
  final String? jobID;
  final List<PostMessageAttachment>? attachments;

  const PostMessageRequest({
    required this.conversationID,
    required this.body,
    this.jobID,
    this.attachments,
  });

  Map<String, dynamic> toJson() => {
    'body': body,
    if (jobID != null) 'jobId': jobID,
    if (attachments != null)
      'attachments': attachments!.map((e) => e.toJson()).toList(),
  };
}

class PostMessageAttachment {
  final String url;
  final String name;
  final String mimeType;

  const PostMessageAttachment({
    required this.url,
    required this.name,
    required this.mimeType,
  });

  Map<String, dynamic> toJson() => {
    'url': url,
    'name': name,
    'mimeType': mimeType,
  };

  factory PostMessageAttachment.fromJson(Map<String, dynamic> json) {
    return PostMessageAttachment(
      url: json['url'] as String? ?? '',
      name: json['name'] as String? ?? '',
      mimeType: json['mimeType'] as String? ?? '',
    );
  }
}
