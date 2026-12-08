class GetCancelServicePreviewResponseData {
  final double paidAmount;
  final double cancellationFee;
  final double refundedAmount;
  final String currency;

  const GetCancelServicePreviewResponseData({
    required this.paidAmount,
    required this.cancellationFee,
    required this.refundedAmount,
    required this.currency,
  });

  factory GetCancelServicePreviewResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetCancelServicePreviewResponseData(
      paidAmount: (json['paidAmount'] as num).toDouble(),
      cancellationFee: (json['cancellationFee'] as num).toDouble(),
      refundedAmount: (json['refundedAmount'] as num).toDouble(),
      currency: json['currency'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'paidAmount': paidAmount,
    'cancellationFee': cancellationFee,
    'refundedAmount': refundedAmount,
    'currency': currency,
  };
}
