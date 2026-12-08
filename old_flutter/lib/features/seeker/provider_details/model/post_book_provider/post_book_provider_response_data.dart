class PostBookProviderResponseData {
  final String id;
  final String description;
  final Map<String, dynamic> category;
  final String engagement;
  final Map<String, dynamic> durationMonths;
  final Map<String, dynamic> locationText;
  final String status;
  final List<Map<String, dynamic>> photos;
  final String clientName;
  final Map<String, dynamic> clientAvatarUrl;
  final String createdAt;

  const PostBookProviderResponseData({
    required this.id,
    required this.description,
    required this.category,
    required this.engagement,
    required this.durationMonths,
    required this.locationText,
    required this.status,
    required this.photos,
    required this.clientName,
    required this.clientAvatarUrl,
    required this.createdAt,
  });

  factory PostBookProviderResponseData.fromJson(Map<String, dynamic> json) {
    return PostBookProviderResponseData(
      id: json['id'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as Map<String, dynamic>? ?? {},
      engagement: json['engagement'] as String? ?? 'single',
      durationMonths: json['durationMonths'] as Map<String, dynamic>? ?? {},
      locationText: json['locationText'] as Map<String, dynamic>? ?? {},
      status: json['status'] as String? ?? 'posted',
      photos:
          (json['photos'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          [],
      clientName: json['clientName'] as String? ?? '',
      clientAvatarUrl: json['clientAvatarUrl'] as Map<String, dynamic>? ?? {},
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'category': category,
      'engagement': engagement,
      'durationMonths': durationMonths,
      'locationText': locationText,
      'status': status,
      'photos': photos,
      'clientName': clientName,
      'clientAvatarUrl': clientAvatarUrl,
      'createdAt': createdAt,
    };
  }
}
