class GetBidNotificationsRequest {
  final int page;
  final int limit;
  final String sortBy;
  final String order;

  const GetBidNotificationsRequest({
    required this.page,
    required this.limit,
    required this.sortBy,
    required this.order,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'order': order,
    };
  }

  Map<String, dynamic> toQueryParams() {
    // Useful when ApiClient expects queryParameters as Map<String, dynamic>
    return toJson();
  }

  @override
  String toString() => 'GetBidNotificationsRequest(${toJson()})';
}
