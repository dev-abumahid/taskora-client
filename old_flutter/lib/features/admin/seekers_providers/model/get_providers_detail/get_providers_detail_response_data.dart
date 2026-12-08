class GetProvidersDetailResponseData {
  final String id;
  final String? name;
  final String? category;
  final String? rating;
  final String status;
  final String joinedAt;
  final double totalEarnings;
  final String currency;
  final String verificationStatus;
  final String? email;
  final String? phone;
  final List<ProviderActivity>? recentActivity;

  const GetProvidersDetailResponseData({
    required this.id,
    this.name,
    this.category,
    this.rating,
    required this.status,
    required this.joinedAt,
    required this.totalEarnings,
    required this.verificationStatus,
    required this.currency,
    this.email,
    this.phone,
    this.recentActivity,
  });

  factory GetProvidersDetailResponseData.fromJson(Map<String, dynamic> json) {
    return GetProvidersDetailResponseData(
      id: json['id'] as String,
      name: json['name'] as String?,
      category: json['category'] as String?,
      rating: json['rating']?.toString(),
      status: json['status'] as String,
      joinedAt: json['joinedAt'] as String,
      totalEarnings: (json['totalEarnings'] as num).toDouble(),
      currency: json['currency'] as String,
      verificationStatus: json['verificationStatus'] as String,
      email: json['email'] as String?,
      phone: json['phone']?.toString(),
      recentActivity: json['recentActivity'] != null
          ? (json['recentActivity'] as List<dynamic>)
                .map(
                  (e) => ProviderActivity.fromJson(e as Map<String, dynamic>),
                )
                .toList()
          : null,
    );
  }
}

class ProviderActivity {
  final String type;
  final String title;

  const ProviderActivity({required this.type, required this.title});

  factory ProviderActivity.fromJson(Map<String, dynamic> json) {
    return ProviderActivity(
      type: json['type'] as String,
      title: json['title'] as String,
    );
  }
}
