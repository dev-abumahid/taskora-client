class GetSeekersDetailResponseData {
  final String id;
  final String name;
  final String email;
  final String status;
  final int totalJobs;
  final String joinedAt;
  final String? phone;
  final List<SeekerActivity>? recentActivity;

  const GetSeekersDetailResponseData({
    required this.id,
    required this.name,
    required this.email,
    required this.status,
    required this.totalJobs,
    required this.joinedAt,
    this.phone,
    this.recentActivity,
  });

  factory GetSeekersDetailResponseData.fromJson(Map<String, dynamic> json) {
    return GetSeekersDetailResponseData(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      status: json['status'] as String,
      totalJobs: json['totalJobs'] as int,
      joinedAt: json['joinedAt'] as String,
      phone: json['phone'] as String?,
      recentActivity: json['recentActivity'] != null
          ? (json['recentActivity'] as List<dynamic>)
                .map((e) => SeekerActivity.fromJson(e as Map<String, dynamic>))
                .toList()
          : null,
    );
  }
}

class SeekerActivity {
  final String type;
  final String title;

  const SeekerActivity({required this.type, required this.title});

  factory SeekerActivity.fromJson(Map<String, dynamic> json) {
    return SeekerActivity(
      type: json['type'] as String,
      title: json['title'] as String,
    );
  }
}
