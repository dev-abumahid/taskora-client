class PostPaymentCheckoutRequest {
  final String id;
  final bool applyCashback;
  final double? cashbackAmount;
  final bool useMaxCashback;

  const PostPaymentCheckoutRequest({
    required this.id,
    this.applyCashback = false,
    this.cashbackAmount,
    this.useMaxCashback = false,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (applyCashback && cashbackAmount != null && cashbackAmount! > 0) {
      num formatted = cashbackAmount!;
      if (formatted == formatted.toInt()) {
        formatted = formatted.toInt();
      }
      map['applyCashback'] = formatted;
      map['useMaxCashback'] = useMaxCashback;
    }
    return map;
  }
}
