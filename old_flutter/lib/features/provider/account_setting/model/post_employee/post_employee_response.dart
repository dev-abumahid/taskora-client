class PostEmployeeResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final String? id;

  PostEmployeeResponse({this.success, this.statusCode, this.message, this.id});

  factory PostEmployeeResponse.fromJson(Map<String, dynamic> json) {
    return PostEmployeeResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      id: json['data']?['id'] ?? json['id'],
    );
  }
}
