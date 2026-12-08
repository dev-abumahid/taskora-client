/// Query parameters for GET /api/jobs/explore
class JobsQueryParams {
  final int page;
  final int limit;
  final String? search;
  final String? locationText;
  final String? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final String sortBy;
  final String order;

  const JobsQueryParams({
    this.page = 1,
    this.limit = 9,
    this.search,
    this.locationText,
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
  });

  Map<String, dynamic> toQueryParams() => {
    'page': page,
    'limit': limit,
    'sortBy': sortBy,
    'order': order,
    if (search != null && search!.isNotEmpty) 'search': search,
    if (locationText != null && locationText!.isNotEmpty)
      'locationText': locationText,
    if (categoryId != null && categoryId!.isNotEmpty) 'categoryId': categoryId,
    if (minPrice != null) 'minPrice': minPrice,
    if (maxPrice != null) 'maxPrice': maxPrice,
  };

  JobsQueryParams copyWith({
    int? page,
    int? limit,
    String? search,
    String? locationText,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
    String? order,
  }) => JobsQueryParams(
    page: page ?? this.page,
    limit: limit ?? this.limit,
    search: search ?? this.search,
    locationText: locationText ?? this.locationText,
    categoryId: categoryId ?? this.categoryId,
    minPrice: minPrice ?? this.minPrice,
    maxPrice: maxPrice ?? this.maxPrice,
    sortBy: sortBy ?? this.sortBy,
    order: order ?? this.order,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is JobsQueryParams &&
        other.page == page &&
        other.limit == limit &&
        other.search == search &&
        other.locationText == locationText &&
        other.categoryId == categoryId &&
        other.minPrice == minPrice &&
        other.maxPrice == maxPrice &&
        other.sortBy == sortBy &&
        other.order == order;
  }

  @override
  int get hashCode => Object.hash(
    page,
    limit,
    search,
    locationText,
    categoryId,
    minPrice,
    maxPrice,
    sortBy,
    order,
  );
}
