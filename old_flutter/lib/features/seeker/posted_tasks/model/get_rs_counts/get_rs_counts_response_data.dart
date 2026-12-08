class GetRsCountsResponseData {
  final int requested;
  final int inProgress;
  final int completed;
  final int cancelled;

  const GetRsCountsResponseData({
    required this.requested,
    required this.inProgress,
    required this.completed,
    required this.cancelled,
  });

  factory GetRsCountsResponseData.fromJson(Map<String, dynamic> json) {
    return GetRsCountsResponseData(
      requested: json['requested'] as int? ?? 0,
      inProgress: json['in_progress'] as int? ?? 0,
      completed: json['completed'] as int? ?? 0,
      cancelled: json['cancelled'] as int? ?? 0,
    );
  }
}
