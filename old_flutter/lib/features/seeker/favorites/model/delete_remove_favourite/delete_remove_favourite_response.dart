class DeleteRemoveFavouriteResponse {
  final dynamic data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const DeleteRemoveFavouriteResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory DeleteRemoveFavouriteResponse.fromJson(Map<String, dynamic> json) {
    return DeleteRemoveFavouriteResponse(
      data: json['data'] as dynamic,
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
