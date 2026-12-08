// =========================================================================
// ITEM MODEL
// =========================================================================
class JobsOverviewItem {
  final String month;
  final double completed;
  final double active;

  const JobsOverviewItem({
    required this.month,
    required this.completed,
    required this.active,
  });

  factory JobsOverviewItem.fromJson(Map<String, dynamic> json) {
    return JobsOverviewItem(
      month: json['month'] as String? ?? '',
      completed: (json['completed'] as num? ?? 0.0).toDouble(),
      active: (json['active'] as num? ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'month': month, 'completed': completed, 'active': active};
  }
}

// =========================================================================
// RESPONSE DATA MODEL
// =========================================================================
class GetJobOverviewChartsResponseData {
  final int year;
  final List<JobsOverviewItem> jobsOverview;
  final double jobChangePercent;

  const GetJobOverviewChartsResponseData({
    required this.year,
    required this.jobsOverview,
    required this.jobChangePercent,
  });

  factory GetJobOverviewChartsResponseData.fromJson(Map<String, dynamic> json) {
    return GetJobOverviewChartsResponseData(
      year: json['year'] as int? ?? DateTime.now().year,
      jobsOverview: (json['jobsOverview'] as List? ?? [])
          .map((i) => JobsOverviewItem.fromJson(i as Map<String, dynamic>))
          .toList(),
      jobChangePercent: (json['jobChangePercent'] as num? ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'year': year,
      'jobsOverview': jobsOverview.map((i) => i.toJson()).toList(),
      'jobChangePercent': jobChangePercent,
    };
  }
}
