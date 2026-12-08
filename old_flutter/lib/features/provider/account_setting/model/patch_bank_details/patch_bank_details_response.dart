class PatchBankDetailsResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final Map<String, dynamic>? data;
  final String? timestamp;

  PatchBankDetailsResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory PatchBankDetailsResponse.fromJson(Map<String, dynamic> json) {
    return PatchBankDetailsResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'],
      timestamp: json['timestamp'],
    );
  }
}
