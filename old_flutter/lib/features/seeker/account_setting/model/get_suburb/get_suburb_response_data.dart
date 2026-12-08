class GetSuburbResponseData {
  final String value;
  final String label;
  final String? postalcode;

  const GetSuburbResponseData({
    required this.value,
    required this.label,
    required this.postalcode,
  });

  factory GetSuburbResponseData.fromJson(Map<String, dynamic> json) {
    return GetSuburbResponseData(
      value: json['value'] as String,
      label: json['label'] as String,
      postalcode: json['postcode'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'value': value,
    'label': label,
    'postcode': postalcode,
  };
}

class GetSuburbResponse {
  final List<GetSuburbResponseData> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetSuburbResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetSuburbResponse.fromJson(Map<String, dynamic> json) {
    return GetSuburbResponse(
      items: (json['items'] as List)
          .map((x) => GetSuburbResponseData.fromJson(x as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      totalPages: json['totalPages'] as int,
    );
  }
}
