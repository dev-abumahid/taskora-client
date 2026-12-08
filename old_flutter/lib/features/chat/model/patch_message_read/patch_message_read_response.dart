class PatchMessageReadResponse {
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;
  final PatchMessageReadData? data;

  const PatchMessageReadResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
    this.data,
  });

  factory PatchMessageReadResponse.fromJson(Map<String, dynamic> json) =>
      PatchMessageReadResponse(
        success: json['success'] as bool? ?? false,
        statusCode: json['statusCode'] as int? ?? 0,
        message: json['message'] as String? ?? '',
        timestamp: json['timestamp'] as String? ?? '',
        data: json['data'] != null
            ? PatchMessageReadData.fromJson(
                json['data'] as Map<String, dynamic>,
              )
            : null,
      );
}

class PatchMessageReadData {
  final bool updated;

  const PatchMessageReadData({required this.updated});

  factory PatchMessageReadData.fromJson(Map<String, dynamic> json) =>
      PatchMessageReadData(updated: json['updated'] as bool? ?? false);
}
