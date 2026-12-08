import 'provider_wallet_model.dart';

class ProviderWalletMockData {
  ProviderWalletMockData._();

  static final ProviderRewardTracker rewardTracker = ProviderRewardTracker(
    registrationReward: 25.00,
    referralRewardPerJob: 15.00,
    totalEarned: 55.00,
    totalPaid: 10.00,
    withdrawableAmount: 25.00,
    daysUntilWithdrawable: 9,
    isEligibleForReward: false,
    qualifyingTaskId: null,
    verifiedCompletedTaskValue: 70.00,
    registrationRewardThreshold: 100.00,
    registrationRewardCredited: false,
  );

  static final ProviderReferralInfo referralInfo = ProviderReferralInfo(
    referralCode: 'PROVIDER-JOHN88',
    referralLink: 'https://taskora.com.au/provider/PROVIDER-JOHN88',
    rewardPerReferral: 15.00,
    totalReferralsCount: 3,
    successfulReferralsCount: 1,
    pendingReferralsCount: 2,
    referrals: [
      ReferredProvider(
        id: 'REF-1',
        name: 'Michael Brown',
        initials: 'MB',
        registeredDate: DateTime.now().subtract(const Duration(days: 3)),
        statusText: 'Completed First Task (\$100+)',
        isQualified: true,
        rewardEarned: 15.00,
      ),
      ReferredProvider(
        id: 'REF-2',
        name: 'Adam Harris',
        initials: 'AH',
        registeredDate: DateTime.now().subtract(const Duration(days: 14)),
        statusText: 'Signed Up',
        isQualified: false,
        rewardEarned: 0.00,
      ),
      ReferredProvider(
        id: 'REF-3',
        name: 'Abraham Smith',
        initials: 'AS',
        registeredDate: DateTime.now().subtract(const Duration(days: 8)),
        statusText: 'Completed First Task (\$80) — Below threshold',
        isQualified: false,
        rewardEarned: 0.00,
      ),
    ],
  );
}
