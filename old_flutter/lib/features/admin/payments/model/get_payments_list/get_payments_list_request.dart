import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetPaymentsListRequest {
  final int page;
  final int limit;
  final String? sortBy;
  final String? order;
  final String? type;
  final int? month;
  final int? week;

  const GetPaymentsListRequest({
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.type,
    this.month,
    this.week,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'order': order,
    };

    if (type != null) {
      map['type'] = type;
    }
    if (month != null) {
      map['month'] = month;
    }
    if (week != null) {
      map['week'] = week;
    }

    return map;
  }
}
