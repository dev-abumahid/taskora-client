class SubmitBidResponse {
  final bool success;
  final int statusCode;
  final String message;

  const SubmitBidResponse({
    required this.success,
    required this.statusCode,
    required this.message,
  });

  factory SubmitBidResponse.fromJson(Map<String, dynamic> json) {
    return SubmitBidResponse(
      success: json['success'] as bool? ?? true,
      statusCode: json['statusCode'] as int? ?? 201,
      message: json['message'] as String? ?? '',
    );
  }
}
