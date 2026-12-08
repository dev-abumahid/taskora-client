class PostSuspendUserData {
  final String id;

  PostSuspendUserData({required this.id});

  factory PostSuspendUserData.fromJson(Map<String, dynamic> json) {
    return PostSuspendUserData(id: json['id'] as String);
  }
}
