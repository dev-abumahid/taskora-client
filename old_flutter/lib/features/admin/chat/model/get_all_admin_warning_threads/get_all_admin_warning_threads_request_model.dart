import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetAllAdminWarningThreadsRequestModel {
  final int page;
  final int limit;
  final String sortBy;
  final String order;
  final bool? isClosed;
  final String? search;

  const GetAllAdminWarningThreadsRequestModel({
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.isClosed,
    this.search,
  });

  Map<String, dynamic> toQueryParameterJson() => {
    'page': page,
    'limit': limit,
    'sortBy': sortBy,
    'order': order,
    if (isClosed != null) 'isClosed': isClosed,
    if (search != null && search!.isNotEmpty) 'search': search,
  };
}
