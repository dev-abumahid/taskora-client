class SendOtpResponseData {
  final String message;

  const SendOtpResponseData({required this.message});

  factory SendOtpResponseData.fromJson(Map<String, dynamic> json) {
    return SendOtpResponseData(message: json['message'] as String? ?? '');
  }
}
