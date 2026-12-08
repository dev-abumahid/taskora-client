class PostSuspendUserRequest {
  final String id;
  final String suspensionReason;

  const PostSuspendUserRequest({
    required this.id,
    required this.suspensionReason,
  });

  Map<String, dynamic> toJson() {
    return {'suspensionReason': suspensionReason};
  }
}
