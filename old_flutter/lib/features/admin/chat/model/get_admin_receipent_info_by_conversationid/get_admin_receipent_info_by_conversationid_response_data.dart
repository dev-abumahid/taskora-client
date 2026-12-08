class GetAdminReceipentInfoByConversationidResponseData {
  final String name;
  final String email;
  final String? avatarUrl;
  final bool? isClosed;

  const GetAdminReceipentInfoByConversationidResponseData({
    required this.name,
    required this.email,
    this.avatarUrl,
    this.isClosed,
  });

  factory GetAdminReceipentInfoByConversationidResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetAdminReceipentInfoByConversationidResponseData(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      isClosed: json['isClosed'] as bool?,
    );
  }
}
