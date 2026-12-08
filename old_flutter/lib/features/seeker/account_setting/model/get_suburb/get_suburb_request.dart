import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetSuburbRequest {
  final int page;
  final int limit;
  final String sortBy;
  final String order;
  final String? search;
  final String? stateId;

  const GetSuburbRequest({
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.search,
    this.stateId,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'order': order,
    };
    if (search != null && search!.isNotEmpty) {
      data['search'] = search;
    }
    if (stateId != null && stateId!.isNotEmpty) {
      data['stateId'] = stateId;
    }
    return data;
  }
}
