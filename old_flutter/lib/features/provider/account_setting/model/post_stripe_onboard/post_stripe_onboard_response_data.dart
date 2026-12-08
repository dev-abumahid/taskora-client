class PostStripeOnboardResponseData {
  final bool? onboarded;
  final bool? chargesEnabled;
  final bool? payoutsEnabled;
  final String? onboardingCompletedAt;
  final String? status;
  final List<String>? requirementsDue;

  PostStripeOnboardResponseData({
    this.onboarded,
    this.chargesEnabled,
    this.payoutsEnabled,
    this.onboardingCompletedAt,
    this.status,
    this.requirementsDue,
  });

  factory PostStripeOnboardResponseData.fromJson(Map<String, dynamic> json) {
    return PostStripeOnboardResponseData(
      // Standard success block mapping
      onboarded: json['onboarded'] as bool?,
      onboardingCompletedAt: json['onboardingCompletedAt'] as String?,

      // Handles both camelCase ('chargesEnabled') and snake_case ('charges_enabled') varieties smoothly
      chargesEnabled:
          (json['chargesEnabled'] ?? json['charges_enabled']) as bool?,
      payoutsEnabled:
          (json['payoutsEnabled'] ?? json['payouts_enabled']) as bool?,

      // Verification outstanding details block mapping
      status: json['status'] as String?,
      requirementsDue: json['requirements_due'] != null
          ? List<String>.from(json['requirements_due'] as Iterable)
          : null,
    );
  }
}
