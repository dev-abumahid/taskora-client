class PostRefundRequestRequest {
  final String jobId;
  final String reason;
  final String comments;
  final List<String> evidenceUrls;

  const PostRefundRequestRequest({
    required this.jobId,
    required this.reason,
    required this.comments,
    required this.evidenceUrls,
  });

  Map<String, dynamic> toJson() => {
    'jobId': jobId,
    'reason': reason,
    'comments': comments,
    'evidenceUrls': evidenceUrls,
  };
}
