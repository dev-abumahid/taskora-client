class GetEmployeeResponseData {
  final String id;
  final String? name;
  final String? designation;
  final String? avatarUrl;

  GetEmployeeResponseData({
    required this.id,
    this.name,
    this.designation,
    this.avatarUrl,
  });

  factory GetEmployeeResponseData.fromJson(Map<String, dynamic> json) {
    return GetEmployeeResponseData(
      id: json['id'] ?? '',
      name: json['name'],
      designation: json['designation'],
      avatarUrl: json['avatarUrl'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'designation': designation,
    'avatarUrl': avatarUrl,
  };
}
