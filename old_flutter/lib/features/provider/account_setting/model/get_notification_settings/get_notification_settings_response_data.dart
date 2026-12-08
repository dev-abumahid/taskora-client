class GetNotificationSettingsResponseData {
  final String? id;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final bool? emailEnabled;
  final bool? pushEnabled;
  final bool? messageAlertsEnabled;
  final UserData? user;

  GetNotificationSettingsResponseData({
    this.id,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.emailEnabled,
    this.pushEnabled,
    this.messageAlertsEnabled,
    this.user,
  });

  factory GetNotificationSettingsResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetNotificationSettingsResponseData(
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

  UserData({this.id});

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(id: json['id']);
  }

  Map<String, dynamic> toJson() {
    return {'id': id};
  }
}
