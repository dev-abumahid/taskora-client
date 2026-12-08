import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetFeedRequest {
  final int page;
  final int limit;
  final String sortBy;
  final String order;
  final String? search;
  final String? locationText;
  final String? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final String? status;

  const GetFeedRequest({
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.search,
    this.locationText,
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.status,
  });

  GetFeedRequest copyWith({
    int? page,
    int? limit,
    String? sortBy,
    String? order,
    String? search,
    String? locationText,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    String? status,
  }) {
    return GetFeedRequest(
      page: page ?? this.page,
      limit: limit ?? this.limit,
      sortBy: sortBy ?? this.sortBy,
      order: order ?? this.order,
      search: search ?? this.search,
      locationText: locationText ?? this.locationText,
      categoryId: categoryId ?? this.categoryId,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toQueryParams() {
    return {
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'order': order,
      if (search != null && search!.isNotEmpty) 'search': search,
      if (locationText != null && locationText!.isNotEmpty)
        'locationText': locationText,
      if (categoryId != null) 'categoryId': categoryId,
      if (minPrice != null) 'minPrice': minPrice,
      if (maxPrice != null) 'maxPrice': maxPrice,
      if (status != null) 'status': status,
    };
  }
}
