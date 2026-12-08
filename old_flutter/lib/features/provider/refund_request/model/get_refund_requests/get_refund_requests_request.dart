import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetRefundRequestsRequest {
  final int page;
  final int limit;
  final String? sortBy;
  final String? order;
  final String? status;

  const GetRefundRequestsRequest({
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.status,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'order': order,
    };
    if (status != null) {
      map['status'] = status;
    }
    return map;
  }
}
