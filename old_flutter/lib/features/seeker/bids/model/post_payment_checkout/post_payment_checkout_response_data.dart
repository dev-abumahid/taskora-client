class PostPaymentCheckoutResponseData {
  final String url;
  final String sessionId;

  const PostPaymentCheckoutResponseData({
    required this.url,
    required this.sessionId,
  });

  factory PostPaymentCheckoutResponseData.fromJson(Map<String, dynamic> json) {
    return PostPaymentCheckoutResponseData(
      url: json['url'] as String,
      sessionId: json['sessionId'] as String,
    );
  }
}
