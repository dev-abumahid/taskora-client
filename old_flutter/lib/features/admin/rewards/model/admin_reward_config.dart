import 'package:flutter/material.dart';

class AdminRewardConfig {
  final double seekerReferralAmount;
  final double seekerFirstTaskBonus;
  final double providerRegistrationBonus;
  final double providerReferralBonus;
  final double taskoraFeePercentage;
  final int cashbackExpiryDays;
  final int lockPeriodStartDays;
  final int lockPeriodEndDays;
  final double minQualifyingTaskAmount;

  const AdminRewardConfig({
    required this.seekerReferralAmount,
    required this.seekerFirstTaskBonus,
    required this.providerRegistrationBonus,
    required this.providerReferralBonus,
    required this.taskoraFeePercentage,
    required this.cashbackExpiryDays,
    required this.lockPeriodStartDays,
    required this.lockPeriodEndDays,
    required this.minQualifyingTaskAmount,
  });
}
