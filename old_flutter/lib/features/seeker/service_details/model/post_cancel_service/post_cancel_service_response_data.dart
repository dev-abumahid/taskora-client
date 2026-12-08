class PostCancelServiceResponseData {
  final String id;
  final double cancellationFee;
  final double refundedAmount;
  final String currency;

  const PostCancelServiceResponseData({
    required this.id,
    required this.cancellationFee,
    required this.refundedAmount,
    required this.currency,
  });

  factory PostCancelServiceResponseData.fromJson(Map<String, dynamic> json) {
    return PostCancelServiceResponseData(
      id: json['id'] as String,
      cancellationFee: (json['cancellationFee'] as num).toDouble(),
      refundedAmount: (json['refundedAmount'] as num).toDouble(),
      currency: json['currency'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'cancellationFee': cancellationFee,
    'refundedAmount': refundedAmount,
    'currency': currency,
  };
}
