class CategoryAssetsResponse {
  final String cover;
  final String subCover;

  const CategoryAssetsResponse({required this.cover, required this.subCover});

  factory CategoryAssetsResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    return CategoryAssetsResponse(
      cover: (data['cover'] ?? data['banner_url']) as String? ?? '',
      subCover:
          (data['subCover'] ?? data['cover'] ?? data['banner_url'])
              as String? ??
          '',
    );
  }
}
