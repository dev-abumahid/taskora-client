import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class JobResponse {
  final List<JobModel> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  JobResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory JobResponse.fromJson(Map<String, dynamic> json) {
    return JobResponse(
      items:
          (json['items'] as List?)?.map((e) => JobModel.fromJson(e)).toList() ??
          [],
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] as int? ?? AppConstants.defaultLimitSize,
      totalPages: json['totalPages'] ?? 0,
    );
  }
}

class JobModel {
  final String id;
  final String category;
  final String budget;
  final String title;
  final String description;
  final String location;
  final String time;

  JobModel({
    required this.id,
    required this.category,
    required this.budget,
    required this.title,
    required this.description,
    required this.location,
    required this.time,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    final categoryRaw = json['category'];
    final categoryName = categoryRaw is Map
        ? (categoryRaw['name'] as String? ?? 'Other')
        : (categoryRaw as String? ?? 'Other');

    final budgetRaw = json['budgetPrice'] ?? json['budget'];
    final budgetStr = budgetRaw != null ? '\$${budgetRaw}' : '\$0';

    final createdAtRaw = json['createdAt'] ?? json['created_at'];

    return JobModel(
      id: json['id'] as String? ?? '',
      category: categoryName,
      budget: budgetStr,
      title: json['title'] ?? 'Task',
      description: json['description'] ?? '',
      location: json['locationText'] ?? json['location'] ?? 'Remote',
      time: createdAtRaw != null
          ? _formatTimeAgo(
              DateTime.tryParse(createdAtRaw.toString()) ?? DateTime.now(),
            )
          : 'Just now',
    );
  }

  static String _formatTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays} days ago';
    if (diff.inHours > 0) return '${diff.inHours} hours ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes} minutes ago';
    return 'Just now';
  }
}
