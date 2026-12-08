class GetNotificationsRequest {
  final int page;
  final int limit;
  final String sortBy;
  final String order;

  const GetNotificationsRequest({
    required this.page,
    required this.limit,
    required this.sortBy,
    required this.order,
  });
}
