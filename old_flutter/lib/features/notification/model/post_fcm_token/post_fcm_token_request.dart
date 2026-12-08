class PostFcmTokenRequest {
  final String token;
  final String platform;

  const PostFcmTokenRequest({required this.token, required this.platform});
  Map<String, dynamic> toJson() => {'token': token, 'platform': platform};
}
