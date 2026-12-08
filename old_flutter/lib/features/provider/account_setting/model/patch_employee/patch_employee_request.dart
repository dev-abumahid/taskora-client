class PatchEmployeeRequest {
  final String id;
  final String? name;
  final String? designation;
  final String? avatarUrl;

  PatchEmployeeRequest({
    required this.id,
    this.name,
    this.designation,
    this.avatarUrl,
  });

  Map<String, dynamic> toBodyJson() {
    final map = <String, dynamic>{};
    if (name != null) map['name'] = name;
    if (designation != null) map['designation'] = designation;
    if (avatarUrl != null) map['avatarUrl'] = avatarUrl;
    return map;
  }
}
