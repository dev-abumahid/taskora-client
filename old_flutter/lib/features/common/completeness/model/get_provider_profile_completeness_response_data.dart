class GetProviderProfileCompletenessResponseData {
  final bool? completed;
  final bool? phoneVerified;
  final String? profile;
  final String? workInfo;
  final String? professionalDetails;
  final String? employees;
  final String? verification;
  final String? certification;
  final String? stripeAccount;
  final String? bankDetail;

  GetProviderProfileCompletenessResponseData({
    this.completed,
    this.phoneVerified,
    this.profile,
    this.workInfo,
    this.professionalDetails,
    this.employees,
    this.verification,
    this.certification,
    this.stripeAccount,
    this.bankDetail,
  });

  factory GetProviderProfileCompletenessResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetProviderProfileCompletenessResponseData(
      completed: json['completed'] as bool?,
      phoneVerified: json['phoneVerified'] as bool?,
      profile: json['profile'] as String?,
      workInfo: json['workInfo'] as String?,
      professionalDetails: json['professionalDetails'] as String?,
      employees: json['employees'] as String?,
      verification: json['verification'] as String?,
      certification: json['certification'] as String?,
      stripeAccount: json['stripeAccount'] as String?,
      bankDetail: json['bankDetail'] as String?,
    );
  }

  GetProviderProfileCompletenessResponseData copyWith({
    bool? completed,
    bool? phoneVerified,
    String? profile,
    String? workInfo,
    String? professionalDetails,
    String? employees,
    String? verification,
    String? certification,
    String? stripeAccount,
    String? bankDetail,
  }) {
    return GetProviderProfileCompletenessResponseData(
      completed: completed ?? this.completed,
      profile: profile ?? this.profile,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      workInfo: workInfo ?? this.workInfo,
      professionalDetails: professionalDetails ?? this.professionalDetails,
      employees: employees ?? this.employees,
      verification: verification ?? this.verification,
      certification: certification ?? this.certification,
      stripeAccount: stripeAccount ?? this.stripeAccount,
      bankDetail: bankDetail ?? this.bankDetail,
    );
  }
}
