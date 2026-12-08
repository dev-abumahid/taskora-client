class GetPaymentStatusCountResponseData {
  final int all;
  final int paid;
  final int due;
  final int refunded;

  const GetPaymentStatusCountResponseData({
    required this.all,
    required this.paid,
    required this.due,
    required this.refunded,
  });

  factory GetPaymentStatusCountResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetPaymentStatusCountResponseData(
      all: json['all'] as int? ?? 0,
      paid: json['paid'] as int? ?? 0,
      due: json['due'] as int? ?? 0,
      refunded: json['refunded'] as int? ?? 0,
    );
  }
}
