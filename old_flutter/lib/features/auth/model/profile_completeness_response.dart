class ProfileCompletenessResponse {
  final bool completed;
  final bool phoneVerified;
  final String profile;
  final String workInfo;
  final String professionalDetails;
  final String employees;
  final String verification;
  final String certification;
  final String stripeAccount;
  final String bankDetail;

  ProfileCompletenessResponse({
    this.completed = false,
    this.phoneVerified = false,
    this.profile = 'missing',
    this.workInfo = 'missing',
    this.professionalDetails = 'missing',
    this.employees = 'missing',
    this.verification = 'missing',
    this.certification = 'missing',
    this.stripeAccount = 'missing',
    this.bankDetail = 'missing',
  });

  factory ProfileCompletenessResponse.fromJson(Map<String, dynamic> json) {
    bool isProfileComplete = false;
    if (json['profile'] is bool) {
      isProfileComplete = json['profile'] as bool;
    } else if (json['profile'] is String) {
      isProfileComplete = json['profile'] == 'completed';
    }

    return ProfileCompletenessResponse(
      completed: json['completed'] as bool? ?? false,
      phoneVerified: json['phoneVerified'] as bool? ?? false,
      profile: isProfileComplete ? 'completed' : 'incomplete',
      workInfo: json['workInfo'] as String? ?? 'missing',
      professionalDetails: json['professionalDetails'] as String? ?? 'missing',
      employees: json['employees'] as String? ?? 'missing',
      verification: json['verification'] as String? ?? 'missing',
      certification: json['certification'] as String? ?? 'missing',
      stripeAccount: json['stripeAccount'] as String? ?? 'missing',
      bankDetail: json['bankDetail'] as String? ?? 'missing',
    );
  }
}
