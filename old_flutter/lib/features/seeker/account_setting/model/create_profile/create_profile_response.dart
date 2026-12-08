class CreateProfileResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final String? id;
  final String? timestamp;

  CreateProfileResponse({
    this.success,
    this.statusCode,
    this.message,
    this.id,
    this.timestamp,
  });

  factory CreateProfileResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return CreateProfileResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      id: data is Map ? data['id']?.toString() : null,
      timestamp: json['timestamp'],
    );
  }
}
