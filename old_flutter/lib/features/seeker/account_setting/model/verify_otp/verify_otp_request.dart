class VerifyOtpRequest {
  final String code;

  VerifyOtpRequest({required this.code});

  Map<String, dynamic> toBodyJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['code'] = code;
    return data;
  }
}
