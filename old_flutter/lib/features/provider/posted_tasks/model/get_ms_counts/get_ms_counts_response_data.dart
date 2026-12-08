class GetMsCountsResponseData {
  final int toDo;
  final int inProgress;
  final int completed;
  final int cancelled;

  const GetMsCountsResponseData({
    required this.toDo,
    required this.inProgress,
    required this.completed,
    required this.cancelled,
  });

  factory GetMsCountsResponseData.fromJson(Map<String, dynamic> json) {
    return GetMsCountsResponseData(
      toDo: json['to_do'] as int? ?? 0,
      inProgress: json['in_progress'] as int? ?? 0,
      completed: json['completed'] as int? ?? 0,
      cancelled: json['cancelled'] as int? ?? 0,
    );
  }
}
