import 'package:flutter/material.dart';

enum LedgerStatus {
  available,
  pending,
  redeemed,
  expired;

  String get label {
    switch (this) {
      case LedgerStatus.available:
        return 'Available';
      case LedgerStatus.pending:
        return 'Pending (7d)';
      case LedgerStatus.redeemed:
        return 'Redeemed';
      case LedgerStatus.expired:
        return 'Expired';
    }
  }

  Color get color {
    switch (this) {
      case LedgerStatus.available:
        return const Color(0xFF10B981); // Success green
      case LedgerStatus.pending:
        return const Color(0xFFF59E0B); // Amber warning
      case LedgerStatus.redeemed:
        return const Color(0xFF3366CC); // Primary blue
      case LedgerStatus.expired:
        return const Color(0xFF9CA3AF); // Muted grey
    }
  }

  Color get backgroundColor {
    switch (this) {
      case LedgerStatus.available:
        return const Color(0xFFECFDF5);
      case LedgerStatus.pending:
        return const Color(0xFFFFFBEB);
      case LedgerStatus.redeemed:
        return const Color(0xFFEFF6FF);
      case LedgerStatus.expired:
        return const Color(0xFFF3F4F6);
    }
  }
}

class SeekerWalletSummary {
  final double availableCashback;
  final double pendingCashback;
  final double totalEarned;
  final double totalRedeemed;
  final double expiringSoonAmount;
  final int expiringSoonDays;
  final String currency;

  /// Sum of successfully completed and verified task values for the registration reward.
  final double verifiedCompletedTaskValue;

  /// Minimum cumulative value configured by admin for registration cashback.
  final double registrationRewardThreshold;

  /// Registration cashback amount configured for Seekers.
  final double registrationRewardAmount;

  /// True once registration cashback has been credited to the wallet.
  final bool registrationRewardCredited;

  const SeekerWalletSummary({
    required this.availableCashback,
    required this.pendingCashback,
    required this.totalEarned,
    required this.totalRedeemed,
    required this.expiringSoonAmount,
    required this.expiringSoonDays,
    this.currency = '\$',
    this.verifiedCompletedTaskValue = 0,
    this.registrationRewardThreshold = 100,
    this.registrationRewardAmount = 15,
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

class CashbackLedgerEntry {
  final String id;
  final String title;
  final String source; // 'referral' | 'first_task' | 'redemption' | 'expired'
  final double amount;
  final bool isCredit;
  final DateTime date;
  final DateTime? expiryDate;
  final int? daysUntilExpiry;
  final LedgerStatus status;
  final String? taskReference;

  const CashbackLedgerEntry({
    required this.id,
    required this.title,
    required this.source,
    required this.amount,
    required this.isCredit,
    required this.date,
    this.expiryDate,
    this.daysUntilExpiry,
    required this.status,
    this.taskReference,
  });
}

class ReferredFriend {
  final String id;
  final String name;
  final String initials;
  final DateTime joinedDate;
  final String statusText;
  final bool isQualified;
  final double rewardEarned;

  const ReferredFriend({
    required this.id,
    required this.name,
    required this.initials,
    required this.joinedDate,
    required this.statusText,
    required this.isQualified,
    required this.rewardEarned,
  });
}

class ReferralInfo {
  final String referralCode;
  final String referralLink;
  final double rewardPerReferral;
  final double friendWelcomeReward;
  final int totalReferralsCount;
  final int successfulReferralsCount;
  final int pendingReferralsCount;
  final List<ReferredFriend> friends;

  const ReferralInfo({
    required this.referralCode,
    required this.referralLink,
    required this.rewardPerReferral,
    required this.friendWelcomeReward,
    required this.totalReferralsCount,
    required this.successfulReferralsCount,
    required this.pendingReferralsCount,
    required this.friends,
  });
}
