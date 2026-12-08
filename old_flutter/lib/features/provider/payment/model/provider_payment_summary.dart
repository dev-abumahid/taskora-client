class ProviderPaymentSummary {
  final double totalEarnings;
  final double totalPending;
  final double totalRefunded;
  final String currency;

  const ProviderPaymentSummary({
    required this.totalEarnings,
    required this.totalPending,
    required this.totalRefunded,
    required this.currency,
  });

  factory ProviderPaymentSummary.fromJson(Map<String, dynamic> json) {
    return ProviderPaymentSummary(
      totalEarnings: (json['totalEarnings'] as num).toDouble(),
      totalPending: (json['totalPending'] as num).toDouble(),
      totalRefunded: (json['totalRefunded'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'AUD',
    );
  }
}
