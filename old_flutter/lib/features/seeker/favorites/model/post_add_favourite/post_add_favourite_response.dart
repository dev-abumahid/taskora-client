class PostAddFavouriteResponse {
  final String data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const PostAddFavouriteResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory PostAddFavouriteResponse.fromJson(Map<String, dynamic> json) {
    return PostAddFavouriteResponse(
      data: json['data']['id'] as String,
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
