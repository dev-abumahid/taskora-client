import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetMyBidsRequest {
  final int page;
  final int limit;
  final String sortBy;
  final String order;
  final String? search;
  final String? bidStatus;
  final String? locationText;
  final String? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final int? month;
  final int? year;

  const GetMyBidsRequest({
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.search,
    this.bidStatus,
    this.locationText,
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.month,
    this.year,
  });

  GetMyBidsRequest copyWith({
    int? page,
    int? limit,
    String? sortBy,
    String? order,
    String? search,
    String? bidStatus,
    String? locationText,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    int? month,
    int? year,
  }) {
    return GetMyBidsRequest(
      page: page ?? this.page,
      limit: limit ?? this.limit,
      sortBy: sortBy ?? this.sortBy,
      order: order ?? this.order,
      search: search ?? this.search,
      bidStatus: bidStatus ?? this.bidStatus,
      locationText: locationText ?? this.locationText,
      categoryId: categoryId ?? this.categoryId,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }

  Map<String, dynamic> toQueryParamsJson() {
    final Map<String, dynamic> params = {
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'order': order,
    };

    if (search != null && search!.isNotEmpty) {
      params['search'] = search;
    }
    if (bidStatus != null && bidStatus!.isNotEmpty) {
      params['bidStatus'] = bidStatus;
    }
    if (locationText != null) {
      params['locationText'] = locationText;
    }
    if (categoryId != null) {
      params['categoryId'] = categoryId;
    }
    if (minPrice != null) {
      params['minPrice'] = minPrice;
    }
    if (maxPrice != null) {
      params['maxPrice'] = maxPrice;
    }
    if (month != null) {
      params['month'] = month;
    }
    if (year != null) {
      params['year'] = year;
    }

    return params;
  }
}
