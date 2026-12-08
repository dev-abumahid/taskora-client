class TestimonialModel {
  final String id;
  final String seekerName;
  final String? seekerAvatarUrl;
  final String jobTitle;
  final double rating;
  final String? title;
  final String? comment;
  final DateTime? createdAt;
  final String? location;
  final String? budget;

  TestimonialModel({
    this.id = '',
    required this.seekerName,
    this.seekerAvatarUrl,
    this.jobTitle = '',
    required this.rating,
    this.title,
    this.comment,
    this.createdAt,
    this.location,
    this.budget,
  });

  factory TestimonialModel.fromJson(Map<String, dynamic> json) {
    return TestimonialModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      seekerName: (json['seekerName'] ?? json['name'] ?? json['userName'] ?? 'Customer').toString(),
      seekerAvatarUrl: (json['seekerAvatarUrl'] ?? json['avatarUrl'] ?? json['avatar']) as String?,
      jobTitle: (json['jobTitle'] ?? json['serviceTitle'] ?? json['category'] ?? '').toString(),
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      title: json['title']?.toString(),
      comment: (json['comment'] ?? json['review'] ?? json['feedback'] ?? '').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      location: (json['location'] ?? json['city'] ?? json['address'])?.toString(),
      budget: (json['budget'] ?? json['price'] ?? json['amount'])?.toString(),
    );
  }
}
