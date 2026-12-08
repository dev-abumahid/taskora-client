class PostSubmitReportRequest {
  final String subjectUserId;
  final String reportKind;
  final String description;
  final List<PostSubmitReportAttachment> attachments;

  PostSubmitReportRequest({
    required this.subjectUserId,
    required this.reportKind,
    required this.description,
    required this.attachments,
  });

  Map<String, dynamic> toBodyJson() {
    return {
      'subjectUserId': subjectUserId,
      'reportKind': reportKind,
      'description': description,
      'attachments': attachments.map((x) => x.toJson()).toList(),
    };
  }
}

class PostSubmitReportAttachment {
  final String url;
  final String name;
  final String mimeType;

  PostSubmitReportAttachment({
    required this.url,
    required this.name,
    required this.mimeType,
  });

  factory PostSubmitReportAttachment.fromJson(Map<String, dynamic> json) {
    return PostSubmitReportAttachment(
      url: json['url'] as String,
      name: json['name'] as String,
      mimeType: json['mimeType'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'url': url, 'name': name, 'mimeType': mimeType};
  }
}
