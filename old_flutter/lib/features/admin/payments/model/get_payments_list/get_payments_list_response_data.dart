class PaymentListItem {
  final String transactionId;
  final String type;
  final String senderName;
  final String senderEmail;
  final double amount;
  final String currency;
  final DateTime date;

  PaymentListItem({
    required this.transactionId,
    required this.type,
    required this.senderName,
    required this.senderEmail,
    required this.amount,
    required this.currency,
    required this.date,
  });

  factory PaymentListItem.fromJson(Map<String, dynamic> json) {
    return PaymentListItem(
      transactionId: json['transactionId'] as String,
      type: json['type'] as String,
      senderName: json['senderName'] as String,
      senderEmail: json['senderEmail'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      date: DateTime.parse(json['date'] as String),
    );
  }
}

class GetPaymentsListResponseData {
  final List<PaymentListItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  GetPaymentsListResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetPaymentsListResponseData.fromJson(Map<String, dynamic> json) {
    return GetPaymentsListResponseData(
      items: (json['items'] as List)
          .map((i) => PaymentListItem.fromJson(i as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      totalPages: json['totalPages'] as int,
    );
  }
}
