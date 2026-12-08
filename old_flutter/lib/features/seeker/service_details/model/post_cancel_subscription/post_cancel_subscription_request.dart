class PostCancelSubscriptionRequest {
  final String id;
  final String reason;
  final String? customReason;

  const PostCancelSubscriptionRequest({
    required this.id,
    required this.reason,
    this.customReason,
  });

  Map<String, dynamic> toJson() => {
    'reason': reason,
    if (customReason != null) 'customReason': customReason,
  };
}
