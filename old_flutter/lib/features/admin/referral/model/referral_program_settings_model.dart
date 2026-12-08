class ReferralProgramSettingsModel {
  final String? id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String program; // 'provider' or 'seeker'
  final bool enabled;
  final double registrationReward;
  final double referralReward;
  final double minimumTaskAmount;
  final bool unlimitedReferrals;
  final int? maxSuccessfulReferrals;
  final int holdingPeriodDays;
  final double? cashbackUsagePercent;
  final bool withdrawalEnabled;
  final List<String> eligibleTaskTypes;
  final bool requireSeekerReview;
  final int? qualificationWindowDays;
  final int velocityLimit24h;
  final String? programLiveFrom;
  final double minimumWithdrawalAmount;
  final String currency;
  final String? createdByAdminId;

  const ReferralProgramSettingsModel({
    this.id,
    this.createdAt,
    this.updatedAt,
    required this.program,
    required this.enabled,
    required this.registrationReward,
    required this.referralReward,
    required this.minimumTaskAmount,
    required this.unlimitedReferrals,
    this.maxSuccessfulReferrals,
    required this.holdingPeriodDays,
    this.cashbackUsagePercent,
    required this.withdrawalEnabled,
    required this.eligibleTaskTypes,
    required this.requireSeekerReview,
    this.qualificationWindowDays,
    required this.velocityLimit24h,
    this.programLiveFrom,
    required this.minimumWithdrawalAmount,
    this.currency = 'AUD',
    this.createdByAdminId,
  });

  factory ReferralProgramSettingsModel.fromJson(Map<String, dynamic> json) {
    return ReferralProgramSettingsModel(
      id: json['id'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
      program: (json['program'] as String?) ?? 'provider',
      enabled: json['enabled'] as bool? ?? true,
      registrationReward: (json['registrationReward'] as num?)?.toDouble() ?? 0.0,
      referralReward: (json['referralReward'] as num?)?.toDouble() ?? 0.0,
      minimumTaskAmount: (json['minimumTaskAmount'] as num?)?.toDouble() ?? 100.0,
      unlimitedReferrals: json['unlimitedReferrals'] as bool? ?? true,
      maxSuccessfulReferrals: (json['maxSuccessfulReferrals'] as num?)?.toInt(),
      holdingPeriodDays: (json['holdingPeriodDays'] as num?)?.toInt() ?? 7,
      cashbackUsagePercent: (json['cashbackUsagePercent'] as num?)?.toDouble(),
      withdrawalEnabled: json['withdrawalEnabled'] as bool? ?? false,
      eligibleTaskTypes: (json['eligibleTaskTypes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          ['bidding_single_task'],
      requireSeekerReview: json['requireSeekerReview'] as bool? ?? false,
      qualificationWindowDays: (json['qualificationWindowDays'] as num?)?.toInt(),
      velocityLimit24h: (json['velocityLimit24h'] as num?)?.toInt() ?? 10,
      programLiveFrom: json['programLiveFrom'] as String?,
      minimumWithdrawalAmount:
          (json['minimumWithdrawalAmount'] as num?)?.toDouble() ?? 0.0,
      currency: (json['currency'] as String?) ?? 'AUD',
      createdByAdminId: json['createdByAdminId'] as String?,
    );
  }

  Map<String, dynamic> toUpdatePayload() {
    final payload = <String, dynamic>{
      'enabled': enabled,
      'registrationReward': registrationReward,
      'referralReward': referralReward,
      'minimumTaskAmount': minimumTaskAmount,
      'unlimitedReferrals': unlimitedReferrals,
      'holdingPeriodDays': holdingPeriodDays,
      'withdrawalEnabled': withdrawalEnabled,
      'eligibleTaskTypes': eligibleTaskTypes,
      'requireSeekerReview': requireSeekerReview,
      'velocityLimit24h': velocityLimit24h,
      'minimumWithdrawalAmount': minimumWithdrawalAmount,
    };

    if (unlimitedReferrals) {
      payload['maxSuccessfulReferrals'] = null;
    } else {
      payload['maxSuccessfulReferrals'] = maxSuccessfulReferrals;
    }

    if (cashbackUsagePercent != null) {
      payload['cashbackUsagePercent'] = cashbackUsagePercent;
    } else {
      payload['cashbackUsagePercent'] = null;
    }

    if (qualificationWindowDays != null) {
      payload['qualificationWindowDays'] = qualificationWindowDays;
    } else {
      payload['qualificationWindowDays'] = null;
    }

    if (programLiveFrom != null && programLiveFrom!.isNotEmpty) {
      payload['programLiveFrom'] = programLiveFrom;
    }

    return payload;
  }

  ReferralProgramSettingsModel copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? program,
    bool? enabled,
    double? registrationReward,
    double? referralReward,
    double? minimumTaskAmount,
    bool? unlimitedReferrals,
    int? maxSuccessfulReferrals,
    int? holdingPeriodDays,
    double? cashbackUsagePercent,
    bool? withdrawalEnabled,
    List<String>? eligibleTaskTypes,
    bool? requireSeekerReview,
    int? qualificationWindowDays,
    int? velocityLimit24h,
    String? programLiveFrom,
    double? minimumWithdrawalAmount,
    String? currency,
    String? createdByAdminId,
  }) {
    return ReferralProgramSettingsModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      program: program ?? this.program,
      enabled: enabled ?? this.enabled,
      registrationReward: registrationReward ?? this.registrationReward,
      referralReward: referralReward ?? this.referralReward,
      minimumTaskAmount: minimumTaskAmount ?? this.minimumTaskAmount,
      unlimitedReferrals: unlimitedReferrals ?? this.unlimitedReferrals,
      maxSuccessfulReferrals: maxSuccessfulReferrals ?? this.maxSuccessfulReferrals,
      holdingPeriodDays: holdingPeriodDays ?? this.holdingPeriodDays,
      cashbackUsagePercent: cashbackUsagePercent ?? this.cashbackUsagePercent,
      withdrawalEnabled: withdrawalEnabled ?? this.withdrawalEnabled,
      eligibleTaskTypes: eligibleTaskTypes ?? this.eligibleTaskTypes,
      requireSeekerReview: requireSeekerReview ?? this.requireSeekerReview,
      qualificationWindowDays: qualificationWindowDays ?? this.qualificationWindowDays,
      velocityLimit24h: velocityLimit24h ?? this.velocityLimit24h,
      programLiveFrom: programLiveFrom ?? this.programLiveFrom,
      minimumWithdrawalAmount: minimumWithdrawalAmount ?? this.minimumWithdrawalAmount,
      currency: currency ?? this.currency,
      createdByAdminId: createdByAdminId ?? this.createdByAdminId,
    );
  }
}
