class PostBookProviderRequest {
  final String providerProfileId;
  final String description;
  final String categoryId;
  final String locationText;
  final String engagement;
  final int durationMonths;
  final List<PostBookProviderPhoto> photos;

  const PostBookProviderRequest({
    required this.providerProfileId,
    required this.description,
    required this.categoryId,
    required this.locationText,
    required this.engagement,
    required this.durationMonths,
    required this.photos,
  });

  Map<String, dynamic> toJson() {
    return {
      'providerProfileId': providerProfileId,
      'description': description,
      'categoryId': categoryId,
      'locationText': locationText,
      'engagement': engagement,
      'durationMonths': durationMonths,
      'photos': photos.map((x) => x.toJson()).toList(),
    };
  }
}

class PostBookProviderPhoto {
  final String fileUrl;
  final int sortOrder;

  const PostBookProviderPhoto({required this.fileUrl, required this.sortOrder});

  Map<String, dynamic> toJson() {
    return {'fileUrl': fileUrl, 'sortOrder': sortOrder};
  }
}
