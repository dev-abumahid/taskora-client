class ProviderPaymentListRequest {
  final int page;
  final int limit;
  final String? status;
  final String? search;

  const ProviderPaymentListRequest({
    this.page = 1,
    this.limit = 20,
    this.status,
    this.search,
  });

  Map<String, dynamic> toQueryParams() {
    final map = <String, dynamic>{'page': page, 'limit': limit};
    if (status != null && status!.isNotEmpty) map['status'] = status;
    if (search != null && search!.isNotEmpty) map['search'] = search;
    return map;
  }
}
