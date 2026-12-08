class GetProvidersListRequestModel {
  final int page;
  final int limit;
  final String sortBy;
  final String order;
  final String? search;
  final bool? isActive;

  GetProvidersListRequestModel({
    this.page = 1,
    this.limit = 50,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.search,
    this.isActive,
  });

  // Using a sentinel object or explicit checks is needed for nullable fields in copyWith.
  // A simpler way for basic types is to accept the nullable value directly if you
  // don't mind passing all parameters to updateFilters every time.
  GetProvidersListRequestModel copyWith({
    int? page,
    int? limit,
    String? sortBy,
    String? order,
    String? Function()? search,
    bool? Function()? isActive,
  }) {
    return GetProvidersListRequestModel(
      page: page ?? this.page,
      limit: limit ?? this.limit,
      sortBy: sortBy ?? this.sortBy,
      order: order ?? this.order,
      search: search != null ? search() : this.search,
      isActive: isActive != null ? isActive() : this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'order': order,
    };
    if (search != null && search!.isNotEmpty) data['search'] = search;
    if (isActive != null) data['isActive'] = isActive;
    return data;
  }
}
