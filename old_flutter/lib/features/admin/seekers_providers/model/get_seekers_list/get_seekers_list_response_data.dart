class GetSeekersListResponseData {
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final List<SeekerItem> items;

  const GetSeekersListResponseData({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.items,
  });

  factory GetSeekersListResponseData.fromJson(Map<String, dynamic> json) {
    return GetSeekersListResponseData(
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      totalPages: json['totalPages'] as int,
      items: (json['items'] as List<dynamic>)
          .map((e) => SeekerItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SeekerItem {
  final String id;
  final String? name;
  final String? email;
  final String status;
  final int totalJobs;
  final String joinedAt;

  const SeekerItem({
    required this.id,
    required this.name,
    required this.email,
    required this.status,
    required this.totalJobs,
    required this.joinedAt,
  });

  factory SeekerItem.fromJson(Map<String, dynamic> json) {
    return SeekerItem(
      id: json['id'] as String,
      name: json['name'] as String?,
      email: json['email'] as String?,
      status: json['status'] as String,
      totalJobs: json['totalJobs'] as int,
      joinedAt: json['joinedAt'] as String,
    );
  }
}
