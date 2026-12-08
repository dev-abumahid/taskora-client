class DeleteEmployeeResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final bool? completed;

  DeleteEmployeeResponse({
    this.success,
    this.statusCode,
    this.message,
    this.completed,
  });

  factory DeleteEmployeeResponse.fromJson(Map<String, dynamic> json) {
    return DeleteEmployeeResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      completed: json['data']?['completed'] ?? json['completed'],
    );
  }
}
