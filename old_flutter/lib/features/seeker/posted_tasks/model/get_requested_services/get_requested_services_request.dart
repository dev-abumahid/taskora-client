import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetRequestedServicesRequest {
  final int page;
  final int limit;
  final String sortBy;
  final String order;
  final String? search;
  final String? status;
  final String? locationText;
  final String? categoryId;

  const GetRequestedServicesRequest({
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.search,
    this.status,
    this.locationText,
    this.categoryId,
  });

  Map<String, dynamic> toQueryParamsJson() {
    final Map<String, dynamic> params = {
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'order': order,
    };

    if (search != null) {
      params['search'] = search;
    }
    if (status != null) {
      params['status'] = status;
    }
    if (locationText != null) {
      params['locationText'] = locationText;
    }
    if (categoryId != null) {
      params['categoryId'] = categoryId;
    }

    return params;
  }
}
