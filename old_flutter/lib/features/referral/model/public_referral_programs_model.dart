class PublicReferralProgramItem {
  final String program; // 'provider' or 'seeker'
  final bool enabled;
  final num registrationReward;
  final num referralReward;
  final num minimumTaskAmount;
  final int holdingPeriodDays;
  final String currency;

  const PublicReferralProgramItem({
    required this.program,
    this.enabled = true,
    this.registrationReward = 0,
    this.referralReward = 0,
    this.minimumTaskAmount = 100,
    this.holdingPeriodDays = 7,
    this.currency = 'AUD',
  });

  factory PublicReferralProgramItem.fromJson(Map<String, dynamic> json) {
    return PublicReferralProgramItem(
      program: (json['program'] as String?)?.toLowerCase() ?? '',
      enabled: json['enabled'] == true,
      registrationReward: (json['registrationReward'] as num?) ?? 0,
      referralReward: (json['referralReward'] as num?) ?? 0,
      minimumTaskAmount: (json['minimumTaskAmount'] as num?) ?? 100,
      holdingPeriodDays: (json['holdingPeriodDays'] as num?)?.toInt() ?? 7,
      currency: (json['currency'] as String?) ?? 'AUD',
    );
  }
}

class PublicReferralProgramsData {
  final bool globalEnabled;
  final List<PublicReferralProgramItem> programs;

  const PublicReferralProgramsData({
    this.globalEnabled = true,
    this.programs = const [],
  });

  PublicReferralProgramItem get providerProgram => programs.firstWhere(
    (p) => p.program == 'provider',
    orElse: () => const PublicReferralProgramItem(
      program: 'provider',
      enabled: true,
      registrationReward: 25,
      referralReward: 15,
      minimumTaskAmount: 100,
      holdingPeriodDays: 7,
      currency: 'AUD',
    ),
  );

  PublicReferralProgramItem get seekerProgram => programs.firstWhere(
    (p) => p.program == 'seeker',
    orElse: () => const PublicReferralProgramItem(
      program: 'seeker',
      enabled: true,
      registrationReward: 15,
      referralReward: 10,
      minimumTaskAmount: 100,
      holdingPeriodDays: 3,
      currency: 'AUD',
    ),
  );

  factory PublicReferralProgramsData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const PublicReferralProgramsData();
    final list = json['programs'] as List<dynamic>? ?? [];
    return PublicReferralProgramsData(
      globalEnabled: json['globalEnabled'] == true,
      programs: list
          .whereType<Map<String, dynamic>>()
          .map((e) => PublicReferralProgramItem.fromJson(e))
          .toList(),
    );
  }
}

class PublicReferralProgramsResponse {
  final bool success;
  final int statusCode;
  final String message;
  final PublicReferralProgramsData data;

  const PublicReferralProgramsResponse({
    this.success = false,
    this.statusCode = 200,
    this.message = '',
    this.data = const PublicReferralProgramsData(),
  });

  factory PublicReferralProgramsResponse.fromJson(Map<String, dynamic> json) {
    return PublicReferralProgramsResponse(
      success: json['success'] == true,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 200,
      message: (json['message'] as String?) ?? '',
      data: PublicReferralProgramsData.fromJson(
        json['data'] as Map<String, dynamic>?,
      ),
    );
  }
}
