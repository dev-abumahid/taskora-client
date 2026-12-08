class PostEmployeeRequest {
  final String name;
  final String designation;
  final String? avatarUrl;

  PostEmployeeRequest({
    required this.name,
    required this.designation,
    this.avatarUrl,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{'name': name, 'designation': designation};
    if (avatarUrl != null) map['avatarUrl'] = avatarUrl;
    return map;
  }
}
