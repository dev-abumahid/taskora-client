class AddCardResponseData {
  final String checkoutUrl;
  final String sessionId;

  const AddCardResponseData({
    required this.checkoutUrl,
    required this.sessionId,
  });

  factory AddCardResponseData.fromJson(Map<String, dynamic> json) {
    return AddCardResponseData(
      checkoutUrl: json['checkout_url'] as String? ?? '',
      sessionId: json['session_id'] as String? ?? '',
    );
  }
}
