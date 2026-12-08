class PostProcessRefundRequestsResponseData {
  final String stripeRefundId;
  final double amount;
  final String status;

  PostProcessRefundRequestsResponseData({
    required this.stripeRefundId,
    required this.amount,
    required this.status,
  });

  factory PostProcessRefundRequestsResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return PostProcessRefundRequestsResponseData(
      stripeRefundId: json['stripeRefundId'],
      amount: (json['amount'] as num).toDouble(),
      status: json['status'],
    );
  }
}
