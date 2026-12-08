class GetNotificationCountData {
  final int count;

  GetNotificationCountData({required this.count});

  factory GetNotificationCountData.fromJson(Map<String, dynamic> json) =>
      GetNotificationCountData(count: json['count'] ?? 0);
}
