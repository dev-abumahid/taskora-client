class GetPaymentSummaryResponseData {
  final double platformRevenue;
  final int totalTransactions;
  final double totalRefunded;
  final String currency;

  const GetPaymentSummaryResponseData({
    required this.platformRevenue,
    required this.totalTransactions,
    required this.totalRefunded,
    required this.currency,
  });

  factory GetPaymentSummaryResponseData.fromJson(Map<String, dynamic> json) {
    return GetPaymentSummaryResponseData(
      platformRevenue: json['platformRevenue'] as double,
      totalTransactions: json['totalTransactions'] as int,
      totalRefunded: json['totalRefunded'] as double,
      currency: json['currency'] as String,
    );
  }
}
