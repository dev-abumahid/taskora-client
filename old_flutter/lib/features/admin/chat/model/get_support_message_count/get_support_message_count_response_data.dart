class GetSupportMessageCountData {
  final int count;

  GetSupportMessageCountData({required this.count});

  factory GetSupportMessageCountData.fromJson(Map<String, dynamic> json) =>
      GetSupportMessageCountData(count: json['count'] ?? 0);
}
