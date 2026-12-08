class PostSupportTicketRequest {
  final String subject;
  final String body;
  final List<String> attachments;

  const PostSupportTicketRequest({
    required this.subject,
    required this.body,
    this.attachments = const [],
  });

  Map<String, dynamic> toBodyJson() {
    return {'subject': subject, 'body': body, 'attachments': attachments};
  }
}
