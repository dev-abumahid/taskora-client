class GetProvidersListResponseData {
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final List<ProviderItem> items;

  const GetProvidersListResponseData({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.items,
  });

  factory GetProvidersListResponseData.fromJson(Map<String, dynamic> json) {
    return GetProvidersListResponseData(
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      totalPages: json['totalPages'] as int,
      items: (json['items'] as List<dynamic>)
          .map((e) => ProviderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ProviderItem {
  final String id;
  final String? name;
  final String? category;
  final String? rating;
  final String status;
  final String joinedAt;
  final double totalEarnings;
  final String currency;
  final String verificationStatus;

  const ProviderItem({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.status,
    required this.joinedAt,
    required this.totalEarnings,
    required this.currency,
    required this.verificationStatus,
  });

  factory ProviderItem.fromJson(Map<String, dynamic> json) {
    return ProviderItem(
      id: json['id'] as String,
      name: json['name'] as String?,
      category: json['category'] as String?,
      rating: json['rating']?.toString(),
      status: json['status'] as String,
      joinedAt: json['joinedAt'] as String,
      totalEarnings: (json['totalEarnings'] as num).toDouble(),
      currency: json['currency'] as String,
      verificationStatus: json['verificationStatus'] as String,
    );
  }
}
