class PostConversationRequest {
  final String recipentID;
  final String body;
  final String? jobID;

  const PostConversationRequest({
    required this.recipentID,
    required this.body,
    this.jobID,
  });

  Map<String, dynamic> toJson() => {
    'recipientId': recipentID,
    'body': body,
    if (jobID != null) 'jobId': jobID,
  };
}
