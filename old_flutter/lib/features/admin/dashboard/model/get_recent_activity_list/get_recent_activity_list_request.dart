import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetRecentActivityListRequest {
  final int page;
  final int limit;
  final String sortBy;
  final String order;
  final String? search;

  const GetRecentActivityListRequest({
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.search,
  });

  GetRecentActivityListRequest copyWith({
    int? page,
    int? limit,
    String? sortBy,
    String? order,
    String? search,
  }) {
    return GetRecentActivityListRequest(
      page: page ?? this.page,
      limit: limit ?? this.limit,
      sortBy: sortBy ?? this.sortBy,
      order: order ?? this.order,
      search: search ?? this.search,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'order': order,
      if (search != null && search!.isNotEmpty) 'search': search,
    };
  }
}
