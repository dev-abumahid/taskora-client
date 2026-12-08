class GetStripeStatusResponseData {
  final bool? onboarded;
  final String? state;
  final bool? chargesEnabled;
  final bool? payoutsEnabled;
  final List<String>? requirementsDue;
  final String? disabledReason;
  final String? onboardingCompletedAt;
  final String? requirementsSyncedAt;
  final String? email;

  GetStripeStatusResponseData({
    this.onboarded,
    this.state,
    this.chargesEnabled,
    this.payoutsEnabled,
    this.requirementsDue,
    this.disabledReason,
    this.onboardingCompletedAt,
    this.requirementsSyncedAt,
    this.email,
  });

  factory GetStripeStatusResponseData.fromJson(Map<String, dynamic> json) {
    return GetStripeStatusResponseData(
      onboarded: json['onboarded'] as bool?,
      state: json['state'] as String?,
      chargesEnabled: json['chargesEnabled'] as bool?,
      payoutsEnabled: json['payoutsEnabled'] as bool?,
      // Safe parsing for JSON dynamic list -> List<String>
      requirementsDue: json['requirementsDue'] != null
          ? List<String>.from(json['requirementsDue'] as List)
          : null,
      disabledReason: json['disabledReason'] as String?,
      onboardingCompletedAt: json['onboardingCompletedAt'] as String?,
      requirementsSyncedAt: json['requirementsSyncedAt'] as String?,
      email: json['email'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'onboarded': onboarded,
      'state': state,
      'chargesEnabled': chargesEnabled,
      'payoutsEnabled': payoutsEnabled,
      'requirementsDue': requirementsDue,
      'disabledReason': disabledReason,
      'onboardingCompletedAt': onboardingCompletedAt,
      'requirementsSyncedAt': requirementsSyncedAt,
      'email': email,
    };
  }
}
