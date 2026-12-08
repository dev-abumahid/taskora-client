import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetMessagesRequest {
  final String conversationID;
  final int? page;
  final int? limit;
  final String? sortBy;
  final String? order;
  final String? search;

  const GetMessagesRequest({
    required this.conversationID,
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'createdAt',
    this.order = 'DESC',
    this.search,
  });

  Map<String, dynamic> toQueryParameterJson() => {
    if (page != null) 'page': page,
    if (limit != null) 'limit': limit,
    if (sortBy != null) 'sortBy': sortBy,
    if (order != null) 'order': order,
    if (search != null) 'search': search,
  };
}
