class PostWarningThreadsMessageRequestModel {
  final String id;
  final String body;
  final List<String>? attachments;

  const PostWarningThreadsMessageRequestModel({
    required this.id,
    required this.body,
    this.attachments,
  });

  Map<String, dynamic> toJson() => {
    'body': body,
    if (attachments != null) 'attachments': attachments,
  };
}
