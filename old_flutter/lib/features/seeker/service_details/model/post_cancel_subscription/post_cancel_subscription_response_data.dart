class PostCancelSubscriptionResponseData {
  final String subscriptionId;
  final String status;
  final bool cancelAtPeriodEnd;
  final String cancellationReason;
  final String message;

  const PostCancelSubscriptionResponseData({
    required this.subscriptionId,
    required this.status,
    required this.cancelAtPeriodEnd,
    required this.cancellationReason,
    required this.message,
  });

  factory PostCancelSubscriptionResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return PostCancelSubscriptionResponseData(
      subscriptionId: json['subscription_id'] as String? ?? '',
      status: json['status'] as String? ?? '',
      cancelAtPeriodEnd: json['cancel_at_period_end'] as bool? ?? false,
      cancellationReason: json['cancellation_reason'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }
}
