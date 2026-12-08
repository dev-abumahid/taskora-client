class ProviderReview {
  final String id;
  final String seekerName;
  final String? seekerAvatarUrl;
  final String? jobTitle;
  final double rating;
  final String? comment;
  final String? createdAt;

  const ProviderReview({
    required this.id,
    required this.seekerName,
    this.seekerAvatarUrl,
    this.jobTitle,
    required this.rating,
    this.comment,
    this.createdAt,
  });

  factory ProviderReview.fromJson(Map<String, dynamic> json) {
    // seekerAvatarUrl can be String or Map
    String? avatarUrl;
    final av = json['seekerAvatarUrl'];
    if (av is String) {
      avatarUrl = av.isNotEmpty ? av : null;
    } else if (av is Map<String, dynamic>) {
      avatarUrl = av['url']?.toString() ?? av['fileUrl']?.toString();
    }

    // comment can be String or Map
    String? comment;
    final c = json['comment'];
    if (c is String) {
      comment = c.isNotEmpty ? c : null;
    } else if (c is Map<String, dynamic>) {
      comment =
          c['text']?.toString() ?? c.values.whereType<String>().firstOrNull;
    }

    return ProviderReview(
      id: json['id']?.toString() ?? '',
      seekerName: json['seekerName']?.toString() ?? 'Anonymous',
      seekerAvatarUrl: avatarUrl,
      jobTitle: json['jobTitle']?.toString(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      comment: comment,
      createdAt: json['createdAt']?.toString(),
    );
  }
}
