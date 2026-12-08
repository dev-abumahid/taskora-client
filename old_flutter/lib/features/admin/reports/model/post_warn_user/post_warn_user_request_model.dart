class PostWarnUserRequest {
  final String id;
  final String warningMessage;

  const PostWarnUserRequest({required this.id, required this.warningMessage});

  Map<String, dynamic> toJson() {
    return {'warningMessage': warningMessage};
  }
}
