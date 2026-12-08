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
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }
}

class PostWarnUserData {
  final String id;
  final String reportRef;
  final String status;
  final String reportKind;
  final String description;
  final ReportUser reporter;
  final ReportUser subjectUser;
  final String createdAt;
  final String? dismissedReason;
  final String? resolvedAt;
  final String? warningMessage;
  final String? warnedAt;
  final String? suspensionDeadline;

  PostWarnUserData({
    required this.id,
    required this.reportRef,
    required this.status,
    required this.reportKind,
    required this.description,
    required this.reporter,
    required this.subjectUser,
    required this.createdAt,
    this.dismissedReason,
    this.resolvedAt,
    this.warningMessage,
    this.warnedAt,
    this.suspensionDeadline,
  });

  factory PostWarnUserData.fromJson(Map<String, dynamic> json) {
    return PostWarnUserData(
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
      dismissedReason: json['dismissedReason'] as String?,
      resolvedAt: json['resolvedAt'] as String?,
      warningMessage: json['warningMessage'] as String?,
      warnedAt: json['warnedAt'] as String?,
      suspensionDeadline: json['suspensionDeadline'] as String?,
    );
  }
}
