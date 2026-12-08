import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetReportListRequest {
  final int page;
  final int limit;
  final String? sortBy;
  final String? order;
  final String? search;
  final String? status;
  final String? reporterRole;
  final int? month;
  final int? year;

  const GetReportListRequest({
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.search,
    this.status,
    this.reporterRole,
    this.month,
    this.year,
  });

  GetReportListRequest copyWith({
    int? page,
    int? limit,
    String? sortBy,
    String? order,
    Object? Function()? search,
    Object? Function()? status,
    Object? Function()? reporterRole,
    int? month,
    int? year,
  }) {
    return GetReportListRequest(
      page: page ?? this.page,
      limit: limit ?? this.limit,
      sortBy: sortBy ?? this.sortBy,
      order: order ?? this.order,
      search: search != null ? search() as String? : this.search,
      status: status != null ? status() as String? : this.status,
      reporterRole: reporterRole != null
          ? reporterRole() as String?
          : this.reporterRole,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'order': order,
    };

    if (search != null) {
      map['search'] = search;
    }
    if (status != null) {
      map['status'] = status;
    }
    if (reporterRole != null) {
      map['reporterRole'] = reporterRole;
    }
    if (month != null) {
      map['month'] = month;
    }
    if (year != null) {
      map['year'] = year;
    }

    return map;
  }
}
