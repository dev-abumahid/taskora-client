import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetReportableUsersListRequest {
  final int page;
  final int limit;
  final String sortBy;
  final String order;
  final String? search;

  GetReportableUsersListRequest({
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.search,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'page': page.toString(),
      'limit': limit.toString(),
      'sortBy': sortBy,
      'order': order,
    };
    if (search != null && search!.isNotEmpty) {
      data['search'] = search;
    }
    return data;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GetReportableUsersListRequest &&
          runtimeType == other.runtimeType &&
          page == other.page &&
          limit == other.limit &&
          sortBy == other.sortBy &&
          order == other.order &&
          search == other.search;

  @override
  int get hashCode =>
      page.hashCode ^
      limit.hashCode ^
      sortBy.hashCode ^
      order.hashCode ^
      search.hashCode;
}
