import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetPaymentServicesRequest {
  final int page;
  final int limit;
  final String sortBy;
  final String order;
  final String? search;
  final String? status;
  final String? locationText;
  final String? categoryId;
  final String paymentStatus;

  const GetPaymentServicesRequest({
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.search,
    this.status,
    this.locationText,
    this.categoryId,
    this.paymentStatus = 'all',
  });

  Map<String, dynamic> toQueryParamsJson() {
    final Map<String, dynamic> data = {
      'page': page.toString(),
      'limit': limit.toString(),
      'sortBy': sortBy,
      'order': order,
      'paymentStatus': paymentStatus,
    };

    if (search != null && search!.isNotEmpty) {
      data['search'] = search;
    }
    if (status != null && status!.isNotEmpty) {
      data['status'] = status;
    }
    if (locationText != null && locationText!.isNotEmpty) {
      data['locationText'] = locationText;
    }
    if (categoryId != null && categoryId!.isNotEmpty) {
      data['categoryId'] = categoryId;
    }

    return data;
  }
}
