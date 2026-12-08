class PostWorkInfoResponse {
  final bool? success;
  final int? statusCode;
  final String? message;

  PostWorkInfoResponse({this.success, this.statusCode, this.message});

  factory PostWorkInfoResponse.fromJson(Map<String, dynamic> json) {
    return PostWorkInfoResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
    );
  }
}
