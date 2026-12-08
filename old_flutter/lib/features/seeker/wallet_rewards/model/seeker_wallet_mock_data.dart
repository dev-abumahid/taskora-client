import 'seeker_wallet_model.dart';

class SeekerWalletMockData {
  SeekerWalletMockData._();

  static final SeekerWalletSummary summary = SeekerWalletSummary(
    availableCashback: 45.00,
    pendingCashback: 10.00,
    totalEarned: 65.00,
    totalRedeemed: 10.00,
    expiringSoonAmount: 15.00,
    expiringSoonDays: 14,
    currency: '\$',
    verifiedCompletedTaskValue: 70.00,
    registrationRewardThreshold: 100.00,
    registrationRewardCredited: false,
  );

  static final List<CashbackLedgerEntry> ledgerEntries = [
    CashbackLedgerEntry(
      id: 'TX-1004',
      title: 'Referral reward — Miss Charlotte',
      source: 'referral',
      amount: 10.00,
      isCredit: true,
      date: DateTime.now().subtract(const Duration(days: 2)),
      expiryDate: DateTime.now().add(const Duration(days: 88)),
      daysUntilExpiry: 88,
      status: LedgerStatus.pending,
      taskReference: 'Task #FAST-8821',
    ),
    CashbackLedgerEntry(
      id: 'TX-1003',
      title: 'Redeemed on Home Cleaning Task',
      source: 'redemption',
      amount: 10.00,
      isCredit: false,
      date: DateTime.now().subtract(const Duration(days: 6)),
      status: LedgerStatus.redeemed,
      taskReference: 'Task #TSK-4019',
    ),
    CashbackLedgerEntry(
      id: 'TX-1002',
      title: 'Referral reward — Mr David Lee',
      source: 'referral',
      amount: 10.00,
      isCredit: true,
      date: DateTime.now().subtract(const Duration(days: 18)),
      expiryDate: DateTime.now().add(const Duration(days: 72)),
      daysUntilExpiry: 72,
      status: LedgerStatus.available,
      taskReference: 'Task #FAST-7104',
    ),
    CashbackLedgerEntry(
      id: 'TX-1001',
      title: 'First Task Welcome Cashback',
      source: 'first_task',
      amount: 15.00,
      isCredit: true,
      date: DateTime.now().subtract(const Duration(days: 76)),
      expiryDate: DateTime.now().add(const Duration(days: 14)),
      daysUntilExpiry: 14,
      status: LedgerStatus.available,
      taskReference: 'Task #TASK-1001',
    ),
  ];

  static final ReferralInfo referralInfo = ReferralInfo(
    referralCode: 'TASKORA-MICH74',
    referralLink: 'https://taskora.com.au/ref/TASKORA-MICH74',
    rewardPerReferral: 10.00,
    friendWelcomeReward: 15.00,
    totalReferralsCount: 4,
    successfulReferralsCount: 2,
    pendingReferralsCount: 2,
    friends: [
      ReferredFriend(
        id: 'REF-1',
        name: 'Charlotte Davis',
        initials: 'CD',
        joinedDate: DateTime.now().subtract(const Duration(days: 2)),
        statusText: 'Completed First Task (\$100)',
        isQualified: true,
        rewardEarned: 10.00,
      ),
      ReferredFriend(
        id: 'REF-2',
        name: 'David Lee',
        initials: 'DL',
        joinedDate: DateTime.now().subtract(const Duration(days: 18)),
        statusText: 'Completed First Task (\$120)',
        isQualified: true,
        rewardEarned: 10.00,
      ),
      ReferredFriend(
        id: 'REF-3',
        name: 'Samantha Ray',
        initials: 'SR',
        joinedDate: DateTime.now().subtract(const Duration(days: 5)),
        statusText: 'Signed Up',
        isQualified: false,
        rewardEarned: 0.00,
      ),
      ReferredFriend(
        id: 'REF-4',
        name: 'Liam Wilson',
        initials: 'LW',
        joinedDate: DateTime.now().subtract(const Duration(days: 1)),
        statusText: 'Signed Up',
        isQualified: false,
        rewardEarned: 0.00,
      ),
    ],
  );
}
