class ReferralRevenueReportModel {
  final ReportPeriod period;
  final String currency;
  final double grossTransactionVolume;
  final double grossPlatformFee;
  final double gstCollected;
  final double cashbackRedeemed;
  final double withdrawalsPaid;
  final double realizedRewardCost;
  final double pendingRewardLiability;
  final double availableRewardLiability;
  final double rewardsReversed;
  final double netPlatformRevenue;

  const ReferralRevenueReportModel({
    required this.period,
    required this.currency,
    required this.grossTransactionVolume,
    required this.grossPlatformFee,
    required this.gstCollected,
    required this.cashbackRedeemed,
    required this.withdrawalsPaid,
    required this.realizedRewardCost,
    required this.pendingRewardLiability,
    required this.availableRewardLiability,
    required this.rewardsReversed,
    required this.netPlatformRevenue,
  });

  factory ReferralRevenueReportModel.fromJson(Map<String, dynamic> json) {
    return ReferralRevenueReportModel(
      period: ReportPeriod.fromJson(
        json['period'] as Map<String, dynamic>? ?? {},
      ),
      currency: json['currency'] as String? ?? 'AUD',
      grossTransactionVolume:
          (json['grossTransactionVolume'] as num?)?.toDouble() ?? 0.0,
      grossPlatformFee:
          (json['grossPlatformFee'] as num?)?.toDouble() ?? 0.0,
      gstCollected: (json['gstCollected'] as num?)?.toDouble() ?? 0.0,
      cashbackRedeemed:
          (json['cashbackRedeemed'] as num?)?.toDouble() ?? 0.0,
      withdrawalsPaid:
          (json['withdrawalsPaid'] as num?)?.toDouble() ?? 0.0,
      realizedRewardCost:
          (json['realizedRewardCost'] as num?)?.toDouble() ?? 0.0,
      pendingRewardLiability:
          (json['pendingRewardLiability'] as num?)?.toDouble() ?? 0.0,
      availableRewardLiability:
          (json['availableRewardLiability'] as num?)?.toDouble() ?? 0.0,
      rewardsReversed:
          (json['rewardsReversed'] as num?)?.toDouble() ?? 0.0,
      netPlatformRevenue:
          (json['netPlatformRevenue'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class ReportPeriod {
  final String from;
  final String to;

  const ReportPeriod({
    required this.from,
    required this.to,
  });

  factory ReportPeriod.fromJson(Map<String, dynamic> json) {
    return ReportPeriod(
      from: json['from'] as String? ?? '',
      to: json['to'] as String? ?? '',
    );
  }
}
