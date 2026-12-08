class PostProfessionalDetailsResponse {
  final bool? success;
  final int? statusCode;
  final String? message;

  PostProfessionalDetailsResponse({
    this.success,
    this.statusCode,
    this.message,
  });

  factory PostProfessionalDetailsResponse.fromJson(Map<String, dynamic> json) {
    return PostProfessionalDetailsResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
    );
  }
}
