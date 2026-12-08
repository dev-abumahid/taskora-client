class PatchRejectRefundRequestsRequest {
  final String id;
  final String rejectionReason;
  final List<String> attachmentUrls;

  const PatchRejectRefundRequestsRequest({
    required this.id,
    required this.rejectionReason,
    required this.attachmentUrls,
  });

  Map<String, dynamic> toJson() => {
    'rejectionReason': rejectionReason,
    'attachmentUrls': attachmentUrls,
  };
}
