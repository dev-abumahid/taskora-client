// Models for:
// - GET /api/referrals/me
// - GET /api/referrals/me/progress
// - GET /api/wallet/summary

String formatReferralLinkWithHash(String url) {
  if (url.isEmpty) return url;
  if (url.contains('/#/')) return url;
  if (url.contains('/signup')) {
    return url.replaceFirst('/signup', '/#/signup');
  }
  final uri = Uri.tryParse(url);
  if (uri != null && uri.hasAuthority) {
    final path = uri.path.isNotEmpty ? uri.path : '/';
    final query = uri.hasQuery ? '?${uri.query}' : '';
    return '${uri.scheme}://${uri.authority}/#$path$query';
  }
  return url;
}

class ProgramRules {
  final num registrationReward;
  final num referralReward;
  final num minimumTaskAmount;
  final int holdingPeriodDays;
  final bool unlimitedReferrals;
  final int? maxSuccessfulReferrals;
  final num? cashbackUsagePercent;
  final bool withdrawalEnabled;
  final num minimumWithdrawalAmount;
  final String currency;

  const ProgramRules({
    this.registrationReward = 25,
    this.referralReward = 15,
    this.minimumTaskAmount = 100,
    this.holdingPeriodDays = 7,
    this.unlimitedReferrals = true,
    this.maxSuccessfulReferrals,
    this.cashbackUsagePercent,
    this.withdrawalEnabled = true,
    this.minimumWithdrawalAmount = 10,
    this.currency = 'AUD',
  });

  factory ProgramRules.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProgramRules();
    return ProgramRules(
      registrationReward: (json['registrationReward'] as num?) ?? 25,
      referralReward: (json['referralReward'] as num?) ?? 15,
      minimumTaskAmount: (json['minimumTaskAmount'] as num?) ?? 100,
      holdingPeriodDays: (json['holdingPeriodDays'] as num?)?.toInt() ?? 7,
      unlimitedReferrals: json['unlimitedReferrals'] == true,
      maxSuccessfulReferrals: (json['maxSuccessfulReferrals'] as num?)?.toInt(),
      cashbackUsagePercent: json['cashbackUsagePercent'] as num?,
      withdrawalEnabled: json['withdrawalEnabled'] != false,
      minimumWithdrawalAmount: (json['minimumWithdrawalAmount'] as num?) ?? 10,
      currency: (json['currency'] as String?) ?? 'AUD',
    );
  }
}

class WalletSummaryData {
  final String walletType;
  final num pendingBalance;
  final num availableBalance;
  final num reservedBalance;
  final num redeemedTotal;
  final num withdrawnTotal;
  final num reversedTotal;
  final String currency;
  final bool withdrawalEnabled;
  final num minimumWithdrawalAmount;
  final num? cashbackUsagePercent;

  const WalletSummaryData({
    this.walletType = 'rewards',
    this.pendingBalance = 0,
    this.availableBalance = 0,
    this.reservedBalance = 0,
    this.redeemedTotal = 0,
    this.withdrawnTotal = 0,
    this.reversedTotal = 0,
    this.currency = 'AUD',
    this.withdrawalEnabled = true,
    this.minimumWithdrawalAmount = 10,
    this.cashbackUsagePercent,
  });

  num get totalEarned =>
      availableBalance + pendingBalance + withdrawnTotal + redeemedTotal;

  factory WalletSummaryData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const WalletSummaryData();
    return WalletSummaryData(
      walletType: (json['walletType'] as String?) ?? 'rewards',
      pendingBalance: (json['pendingBalance'] as num?) ?? 0,
      availableBalance: (json['availableBalance'] as num?) ?? 0,
      reservedBalance: (json['reservedBalance'] as num?) ?? 0,
      redeemedTotal: (json['redeemedTotal'] as num?) ?? 0,
      withdrawnTotal: (json['withdrawnTotal'] as num?) ?? 0,
      reversedTotal: (json['reversedTotal'] as num?) ?? 0,
      currency: (json['currency'] as String?) ?? 'AUD',
      withdrawalEnabled: (json['withdrawalEnabled'] == false ||
              (json['settings'] is Map &&
                  json['settings']['withdrawalEnabled'] == false))
          ? false
          : true,
      minimumWithdrawalAmount: (json['minimumWithdrawalAmount'] as num?) ?? 10,
      cashbackUsagePercent: json['cashbackUsagePercent'] as num?,
    );
  }
}

class ReferralProgressData {
  final String program;
  final bool enabled;
  final num total;
  final num minimum;
  final num remaining;
  final bool qualified;
  final List<dynamic> countedJobs;
  final List<dynamic> excludedJobs;

  const ReferralProgressData({
    this.program = 'provider',
    this.enabled = true,
    this.total = 0,
    this.minimum = 100,
    this.remaining = 100,
    this.qualified = false,
    this.countedJobs = const [],
    this.excludedJobs = const [],
  });

  /// Progress ratio from 0.0 to 1.0 based on:
  /// `100 remaining` -> `0% complete`, `80 remaining` -> `20% complete`
  double get progressRatio {
    if (minimum <= 0) return 1.0;
    final completed = (minimum - remaining).clamp(0, minimum);
    return (completed / minimum).clamp(0.0, 1.0).toDouble();
  }

  /// Percentage integer 0-100
  int get progressPercent => (progressRatio * 100).round();

  /// Amount completed so far
  num get completedAmount => (minimum - remaining).clamp(0, minimum);

  factory ReferralProgressData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ReferralProgressData();
    return ReferralProgressData(
      program: (json['program'] as String?) ?? 'provider',
      enabled: json['enabled'] != false,
      total: (json['total'] as num?) ?? 0,
      minimum: (json['minimum'] as num?) ?? 100,
      remaining: (json['remaining'] as num?) ?? 100,
      qualified: json['qualified'] == true,
      countedJobs: (json['countedJobs'] as List<dynamic>?) ?? const [],
      excludedJobs: (json['excludedJobs'] as List<dynamic>?) ?? const [],
    );
  }
}

class ReferralStats {
  final int totalReferred;
  final Map<String, int> byStatus;

  const ReferralStats({
    this.totalReferred = 0,
    this.byStatus = const {},
  });

  int get registeredCount => byStatus['registered'] ?? 0;
  int get rejectedCount => byStatus['rejected'] ?? 0;

  factory ReferralStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ReferralStats();
    final rawByStatus = json['byStatus'];
    final Map<String, int> statusMap = {};
    if (rawByStatus is Map) {
      rawByStatus.forEach((key, value) {
        if (value is num) {
          statusMap[key.toString()] = value.toInt();
        }
      });
    }

    return ReferralStats(
      totalReferred: (json['totalReferred'] as num?)?.toInt() ?? 0,
      byStatus: statusMap,
    );
  }
}

class ReferralSummaryData {
  final bool globalEnabled;
  final String program;
  final bool programEnabled;
  final String referralCode;
  final String shareLink;
  final ProgramRules programRules;
  final WalletSummaryData wallet;
  final ReferralProgressData progress;
  final ReferralStats stats;

  const ReferralSummaryData({
    this.globalEnabled = true,
    this.program = 'provider',
    this.programEnabled = true,
    this.referralCode = '',
    this.shareLink = '',
    this.programRules = const ProgramRules(),
    this.wallet = const WalletSummaryData(),
    this.progress = const ReferralProgressData(),
    this.stats = const ReferralStats(),
  });

  factory ReferralSummaryData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ReferralSummaryData();
    final rawLink = (json['shareLink'] as String?) ?? '';
    return ReferralSummaryData(
      globalEnabled: json['globalEnabled'] != false,
      program: (json['program'] as String?) ?? 'provider',
      programEnabled: json['programEnabled'] != false,
      referralCode: (json['referralCode'] as String?) ?? '',
      shareLink: formatReferralLinkWithHash(rawLink),
      programRules: ProgramRules.fromJson(json['programRules'] as Map<String, dynamic>?),
      wallet: WalletSummaryData.fromJson(json['wallet'] as Map<String, dynamic>?),
      progress: ReferralProgressData.fromJson(json['progress'] as Map<String, dynamic>?),
      stats: ReferralStats.fromJson(json['stats'] as Map<String, dynamic>?),
    );
  }
}

class ReferralSummaryResponse {
  final bool success;
  final int statusCode;
  final String message;
  final ReferralSummaryData data;
  final String? timestamp;

  const ReferralSummaryResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
    this.timestamp,
  });

  factory ReferralSummaryResponse.fromJson(Map<String, dynamic> json) {
    return ReferralSummaryResponse(
      success: json['success'] == true,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 200,
      message: (json['message'] as String?) ?? '',
      data: ReferralSummaryData.fromJson(json['data'] as Map<String, dynamic>?),
      timestamp: json['timestamp'] as String?,
    );
  }
}

class ReferralProgressResponse {
  final bool success;
  final int statusCode;
  final String message;
  final ReferralProgressData data;
  final String? timestamp;

  const ReferralProgressResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
    this.timestamp,
  });

  factory ReferralProgressResponse.fromJson(Map<String, dynamic> json) {
    return ReferralProgressResponse(
      success: json['success'] == true,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 200,
      message: (json['message'] as String?) ?? '',
      data: ReferralProgressData.fromJson(json['data'] as Map<String, dynamic>?),
      timestamp: json['timestamp'] as String?,
    );
  }
}

class WalletSummaryResponse {
  final bool success;
  final int statusCode;
  final String message;
  final WalletSummaryData data;
  final String? timestamp;

  const WalletSummaryResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
    this.timestamp,
  });

  factory WalletSummaryResponse.fromJson(Map<String, dynamic> json) {
    return WalletSummaryResponse(
      success: json['success'] == true,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 200,
      message: (json['message'] as String?) ?? '',
      data: WalletSummaryData.fromJson(json['data'] as Map<String, dynamic>?),
      timestamp: json['timestamp'] as String?,
    );
  }
}
