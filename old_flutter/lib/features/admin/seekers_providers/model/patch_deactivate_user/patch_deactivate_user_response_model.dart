class PatchDeactivateUserResponseModel {
  final String? id;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const PatchDeactivateUserResponseModel({
    required this.id,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory PatchDeactivateUserResponseModel.fromJson(Map<String, dynamic> json) {
    return PatchDeactivateUserResponseModel(
      id: json['data']['id'] as String?,
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
