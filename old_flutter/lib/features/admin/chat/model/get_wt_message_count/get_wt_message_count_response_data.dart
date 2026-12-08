class GetWtMessageCountResponseData {
  final int count;

  GetWtMessageCountResponseData({required this.count});

  factory GetWtMessageCountResponseData.fromJson(Map<String, dynamic> json) =>
      GetWtMessageCountResponseData(count: json['count'] ?? 0);
}
