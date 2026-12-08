class ProviderPaymentItem {
  final String id;
  final String jobId;
  final String jobTitle;
  final String clientName;
  final double amount;
  final String currency;
  final String status;
  final String? invoiceUrl;
  final DateTime createdAt;

  const ProviderPaymentItem({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.clientName,
    required this.amount,
    required this.currency,
    required this.status,
    this.invoiceUrl,
    required this.createdAt,
  });

  factory ProviderPaymentItem.fromJson(Map<String, dynamic> json) {
    return ProviderPaymentItem(
      id: json['id'] as String,
      jobId: json['jobId'] as String? ?? '',
      jobTitle: json['jobTitle'] as String,
      clientName: json['clientName'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'AUD',
      status: json['status'] as String,
      invoiceUrl: json['invoiceUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
