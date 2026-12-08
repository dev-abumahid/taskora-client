class ReferralOverviewModel {
  final ReferralMetrics referrals;
  final RewardsByStatus rewardsByStatus;
  final AmountCount cashbackRedeemed;
  final AmountCount withdrawalsPaid;
  final int openFraudFlags;
  final int openDisputes;

  const ReferralOverviewModel({
    required this.referrals,
    required this.rewardsByStatus,
    required this.cashbackRedeemed,
    required this.withdrawalsPaid,
    required this.openFraudFlags,
    required this.openDisputes,
  });

  factory ReferralOverviewModel.fromJson(Map<String, dynamic> json) {
    return ReferralOverviewModel(
      referrals: ReferralMetrics.fromJson(
        json['referrals'] as Map<String, dynamic>? ?? {},
      ),
      rewardsByStatus: RewardsByStatus.fromJson(
        json['rewardsByStatus'] as Map<String, dynamic>? ?? {},
      ),
      cashbackRedeemed: AmountCount.fromJson(
        json['cashbackRedeemed'] as Map<String, dynamic>? ?? {},
      ),
      withdrawalsPaid: AmountCount.fromJson(
        json['withdrawalsPaid'] as Map<String, dynamic>? ?? {},
      ),
      openFraudFlags: (json['openFraudFlags'] as num?)?.toInt() ?? 0,
      openDisputes: (json['openDisputes'] as num?)?.toInt() ?? 0,
    );
  }
}

class ReferralMetrics {
  final int totalReferrals;
  final int qualifiedReferrals;
  final int registeredReferrals;
  final int rejectedReferrals;
  final int fraudFlaggedReferrals;

  const ReferralMetrics({
    required this.totalReferrals,
    required this.qualifiedReferrals,
    required this.registeredReferrals,
    required this.rejectedReferrals,
    required this.fraudFlaggedReferrals,
  });

  factory ReferralMetrics.fromJson(Map<String, dynamic> json) {
    return ReferralMetrics(
      totalReferrals: (json['total_referrals'] as num?)?.toInt() ?? 0,
      qualifiedReferrals: (json['qualified_referrals'] as num?)?.toInt() ?? 0,
      registeredReferrals: (json['registered_referrals'] as num?)?.toInt() ?? 0,
      rejectedReferrals: (json['rejected_referrals'] as num?)?.toInt() ?? 0,
      fraudFlaggedReferrals:
          (json['fraud_flagged_referrals'] as num?)?.toInt() ?? 0,
    );
  }

  double get qualificationRate =>
      totalReferrals > 0 ? (qualifiedReferrals / totalReferrals) * 100 : 0.0;
}

class RewardsByStatus {
  final AmountCount onHold;
  final AmountCount available;
  final AmountCount reversed;

  const RewardsByStatus({
    required this.onHold,
    required this.available,
    required this.reversed,
  });

  factory RewardsByStatus.fromJson(Map<String, dynamic> json) {
    return RewardsByStatus(
      onHold: AmountCount.fromJson(
        json['on_hold'] as Map<String, dynamic>? ?? {},
      ),
      available: AmountCount.fromJson(
        json['available'] as Map<String, dynamic>? ?? {},
      ),
      reversed: AmountCount.fromJson(
        json['reversed'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class AmountCount {
  final double amount;
  final int count;

  const AmountCount({
    required this.amount,
    required this.count,
  });

  factory AmountCount.fromJson(Map<String, dynamic> json) {
    return AmountCount(
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}
