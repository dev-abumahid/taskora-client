class GetConversationRequest {
  final int? page;
  final int? limit;
  final String? sortBy;
  final String? order;
  final String? search;

  const GetConversationRequest({
    this.page,
    this.limit,
    this.sortBy,
    this.order,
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
