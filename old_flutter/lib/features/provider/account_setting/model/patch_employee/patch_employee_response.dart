class PatchEmployeeResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final String? id;

  PatchEmployeeResponse({this.success, this.statusCode, this.message, this.id});

  factory PatchEmployeeResponse.fromJson(Map<String, dynamic> json) {
    return PatchEmployeeResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      id: json['data']?['id'] ?? json['id'],
    );
  }
}
