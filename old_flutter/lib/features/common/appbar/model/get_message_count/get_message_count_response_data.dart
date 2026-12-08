class GetMessageCountData {
  final int count;

  GetMessageCountData({required this.count});

  factory GetMessageCountData.fromJson(Map<String, dynamic> json) =>
      GetMessageCountData(count: json['count'] ?? 0);
}
