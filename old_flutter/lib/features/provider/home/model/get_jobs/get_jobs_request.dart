import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetJobsRequest {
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
  final int? month;
  final int? year;

  const GetJobsRequest({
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
    this.month,
    this.year,
  });

  Map<String, dynamic> toQueryParams() => {
    'page': page,
    'limit': limit,
    'sortBy': sortBy,
    'order': order,
    if (search?.isNotEmpty == true) 'search': search,
    if (locationText?.isNotEmpty == true) 'locationText': locationText,
    if (categoryId != null) 'categoryId': categoryId,
    if (minPrice != null) 'minPrice': minPrice,
    if (maxPrice != null) 'maxPrice': maxPrice,
    if (status != null) 'status': status,
    if (month != null) 'month': month,
    if (year != null) 'year': year,
  };
}
