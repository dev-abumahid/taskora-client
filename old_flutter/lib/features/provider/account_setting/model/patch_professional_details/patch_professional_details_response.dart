class PatchProfessionalDetailsResponse {
  final bool? success;
  final int? statusCode;
  final String? message;

  PatchProfessionalDetailsResponse({
    this.success,
    this.statusCode,
    this.message,
  });

  factory PatchProfessionalDetailsResponse.fromJson(Map<String, dynamic> json) {
    return PatchProfessionalDetailsResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
    );
  }
}
