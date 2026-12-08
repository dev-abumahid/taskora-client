import 'package:flutter/material.dart';

enum ProviderRewardStatus {
  eligible,
  claimed,
  paid,
  pending;

  String get label {
    switch (this) {
      case ProviderRewardStatus.eligible:
        return 'Eligible for \$25';
      case ProviderRewardStatus.claimed:
        return 'Claimed';
      case ProviderRewardStatus.paid:
        return 'Withdrawable';
      case ProviderRewardStatus.pending:
        return 'Pending (7–14d)';
    }
  }

  Color get color {
    switch (this) {
      case ProviderRewardStatus.eligible:
        return const Color(0xFFF59E0B); // Amber
      case ProviderRewardStatus.claimed:
        return const Color(0xFF3366CC); // Blue
      case ProviderRewardStatus.paid:
        return const Color(0xFF10B981); // Green
      case ProviderRewardStatus.pending:
        return const Color(0xFFD97706); // Orange
    }
  }

  Color get backgroundColor {
    switch (this) {
      case ProviderRewardStatus.eligible:
        return const Color(0xFFFFFBEB);
      case ProviderRewardStatus.claimed:
        return const Color(0xFFEFF6FF);
      case ProviderRewardStatus.paid:
        return const Color(0xFFECFDF5);
      case ProviderRewardStatus.pending:
        return const Color(0xFFFFFBEB);
    }
  }
}

class ProviderRewardTracker {
  final double registrationReward;
  final double referralRewardPerJob;
  final double totalEarned;
  final double totalPaid;
  final double withdrawableAmount;
  final int daysUntilWithdrawable;
  final bool isEligibleForReward;
  final String? qualifyingTaskId;

  /// Sum of successfully completed and verified task values toward registration reward.
  final double verifiedCompletedTaskValue;

  /// Minimum cumulative value configured by admin for registration reward eligibility.
  final double registrationRewardThreshold;

  /// True only after the registration reward has been credited to the wallet.
  final bool registrationRewardCredited;

  const ProviderRewardTracker({
    required this.registrationReward,
    required this.referralRewardPerJob,
    required this.totalEarned,
    required this.totalPaid,
    required this.withdrawableAmount,
    required this.daysUntilWithdrawable,
    required this.isEligibleForReward,
    this.qualifyingTaskId,
    this.verifiedCompletedTaskValue = 0,
    this.registrationRewardThreshold = 100,
    this.registrationRewardCredited = false,
  });

  double get registrationProgress {
    if (registrationRewardThreshold <= 0) return 1;
    return (verifiedCompletedTaskValue / registrationRewardThreshold)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  bool get shouldShowRegistrationRewardProgress => !registrationRewardCredited;
}

class ReferredProvider {
  final String id;
  final String name;
  final String initials;
  final DateTime registeredDate;
  final String statusText;
  final bool isQualified;
  final double rewardEarned;

  const ReferredProvider({
    required this.id,
    required this.name,
    required this.initials,
    required this.registeredDate,
    required this.statusText,
    required this.isQualified,
    required this.rewardEarned,
  });
}

class ProviderReferralInfo {
  final String referralCode;
  final String referralLink;
  final double rewardPerReferral;
  final int totalReferralsCount;
  final int successfulReferralsCount;
  final int pendingReferralsCount;
  final List<ReferredProvider> referrals;

  const ProviderReferralInfo({
    required this.referralCode,
    required this.referralLink,
    required this.rewardPerReferral,
    required this.totalReferralsCount,
    required this.successfulReferralsCount,
    required this.pendingReferralsCount,
    required this.referrals,
  });
}
