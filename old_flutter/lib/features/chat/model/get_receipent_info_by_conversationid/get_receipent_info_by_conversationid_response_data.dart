class GetReceipentInfoByConversationidResponseData {
  final String name;
  final String email;
  final String? avatarUrl;
  final bool isDeleted;

  const GetReceipentInfoByConversationidResponseData({
    required this.name,
    required this.email,
    required this.isDeleted,
    this.avatarUrl,
  });

  factory GetReceipentInfoByConversationidResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetReceipentInfoByConversationidResponseData(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      isDeleted: json['isDeleted'] as bool? ?? false,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }
}
