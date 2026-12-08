class PatchNotificationSettingsResponseData {
  final String? id;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final bool? emailEnabled;
  final bool? pushEnabled;
  final bool? messageAlertsEnabled;
  final UserData? user;

  PatchNotificationSettingsResponseData({
    this.id,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.emailEnabled,
    this.pushEnabled,
    this.messageAlertsEnabled,
    this.user,
  });

  factory PatchNotificationSettingsResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return PatchNotificationSettingsResponseData(
      id: json['id'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      deletedAt: json['deletedAt'],
      emailEnabled: json['emailEnabled'],
      pushEnabled: json['pushEnabled'],
      messageAlertsEnabled: json['messageAlertsEnabled'],
      user: json['user'] != null ? UserData.fromJson(json['user']) : null,
    );
  }
}

class UserData {
  final String? id;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final String? email;
  final String? role;
  final bool? emailVerified;
  final bool? isActive;
  final bool? isSuspended;
  final String? suspendedAt;
  final String? suspensionReason;

  UserData({
    this.id,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.email,
    this.role,
    this.emailVerified,
    this.isActive,
    this.isSuspended,
    this.suspendedAt,
    this.suspensionReason,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      deletedAt: json['deletedAt'],
      email: json['email'],
      role: json['role'],
      emailVerified: json['emailVerified'],
      isActive: json['isActive'],
      isSuspended: json['isSuspended'],
      suspendedAt: json['suspendedAt'],
      suspensionReason: json['suspensionReason'],
    );
  }
}
