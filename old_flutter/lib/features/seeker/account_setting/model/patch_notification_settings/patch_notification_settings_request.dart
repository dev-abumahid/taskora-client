class PatchNotificationSettingsRequest {
  final bool? emailEnabled;
  final bool? pushEnabled;
  final bool? messageAlertsEnabled;

  PatchNotificationSettingsRequest({
    this.emailEnabled,
    this.pushEnabled,
    this.messageAlertsEnabled,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (emailEnabled != null) data['emailEnabled'] = emailEnabled;
    if (pushEnabled != null) data['pushEnabled'] = pushEnabled;
    if (messageAlertsEnabled != null) {
      data['messageAlertsEnabled'] = messageAlertsEnabled;
    }
    return data;
  }
}
