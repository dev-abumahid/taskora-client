class ReportUser {
  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;

  ReportUser({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.avatarUrl,
  });

  factory ReportUser.fromJson(Map<String, dynamic> json) {
    return ReportUser(
      id: json['id'] as String,
      email: json['email'] as String,
      firstName: json['firstName'] is String ? json['firstName'] : null,
      lastName: json['lastName'] is String ? json['lastName'] : null,
      avatarUrl: json['avatarUrl'] is String ? json['avatarUrl'] : null,
    );
  }
}

class ReportListItem {
  final String id;
  final String reportRef;
  final String status;
  final String reportKind;
  final String description;
  final ReportUser reporter;
  final ReportUser subjectUser;
  final String createdAt;
  final String? warningThreadId;

  ReportListItem({
    required this.id,
    required this.reportRef,
    required this.status,
    required this.reportKind,
    required this.description,
    required this.reporter,
    required this.subjectUser,
    required this.createdAt,
    required this.warningThreadId,
  });

  factory ReportListItem.fromJson(Map<String, dynamic> json) {
    return ReportListItem(
      id: json['id'] as String,
      reportRef: json['reportRef'] as String,
      status: json['status'] as String,
      reportKind: json['reportKind'] as String,
      description: json['description'] as String,
      reporter: ReportUser.fromJson(json['reporter'] as Map<String, dynamic>),
      subjectUser: ReportUser.fromJson(
        json['subjectUser'] as Map<String, dynamic>,
      ),
      createdAt: json['createdAt'] as String,
      warningThreadId: json['warningThreadId'] as String?,
    );
  }
}

class GetReportListResponseData {
  final List<ReportListItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  GetReportListResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetReportListResponseData.fromJson(Map<String, dynamic> json) {
    return GetReportListResponseData(
      items: (json['items'] as List)
          .map((i) => ReportListItem.fromJson(i as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      totalPages: json['totalPages'] as int,
    );
  }
}
