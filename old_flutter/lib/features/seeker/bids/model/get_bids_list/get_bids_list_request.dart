import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetBidsListRequest {
  final String id;
  final int page;
  final int limit;
  final String sortBy;
  final String order;
  final String? search;
  final String? locationText;
  final String? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final int? month;
  final int? year;
  final String? paymentStatus;

  const GetBidsListRequest({
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.search,
    this.locationText,
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.month,
    this.year,
    this.paymentStatus,
    required this.id,
  });

  Map<String, dynamic> toQueryParameters() {
    final Map<String, dynamic> params = {
      'page': page.toString(),
      'limit': limit.toString(),
      'sortBy': sortBy,
      'order': order,
    };

    if (paymentStatus != null) {
      params['paymentStatus'] = paymentStatus;
    }
    if (search != null && search!.isNotEmpty) {
      params['search'] = search;
    }
    if (locationText != null && locationText!.isNotEmpty) {
      params['locationText'] = locationText;
    }
    if (categoryId != null && categoryId!.isNotEmpty) {
      params['categoryId'] = categoryId;
    }
    if (minPrice != null) {
      params['minPrice'] = minPrice.toString();
    }
    if (maxPrice != null) {
      params['maxPrice'] = maxPrice.toString();
    }
    if (month != null) {
      params['month'] = month.toString();
    }
    if (year != null) {
      params['year'] = year.toString();
    }

    return params;
  }
}
