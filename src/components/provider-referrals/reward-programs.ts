import { PATHS } from "@/routes/paths";
import { ALL, type T_filter_option } from "./wallet-filters";

/** Whose rewards wallet a page shows: the provider's or the seeker's. */
export type T_reward_program = "provider" | "seeker";

type T_program_config = {
  /** `walletType` of GET /wallet/transactions. */
  walletType: string;
  /** Full ledger page, and where its back button goes. */
  transactionsPath: string;
  rewardsPath: string;
  tabs: { rewards: string; transactions: string; referred: string };
  /** Shorter tab labels for phones. */
  shortTabs: { rewards: string; transactions: string; referred: string };
  rewardHistoryTitle: string;
  rewardDialogTitle: string;
  rewardDialogDescription: string;
  ledgerTitle: string;
  ledgerPageTitle: string;
  referredTitle: string;
  referredEmptyTitle: string;
  referredEmptyMessage: string;
  referredNoun: string;
  /** Text of the fourth balance card (withdrawn vs redeemed). */
  spentLabel: string;
  spentSubtitle: string;
  availableSubtitle: string;
  /** Used when the API has no amount yet (Flutter fallbacks). */
  fallbackRegistrationReward: number;
  fallbackReferralReward: number;
  fallbackThreshold: number;
  registrationText: (threshold: string, reward: string) => string;
  registrationDoneText: (threshold: string, reward: string) => string;
  shareMessage: (code: string, link: string, reward: number) => string;
  /** Whether "Share via" offers SMS as well. */
  shareBySms: boolean;
  rewardStatusOptions: T_filter_option[];
  rewardTypeOptions: T_filter_option[];
  transactionTypeOptions: T_filter_option[];
};

const COMMON_TRANSACTION_TYPES: T_filter_option[] = [
  { value: "reward_activation", label: "Reward Activation" },
  { value: "reward_reversal", label: "Reward Reversal" },
  { value: "refund_adjustment", label: "Refund Adjustment" },
  { value: "admin_adjustment", label: "Admin Adjustment" },
];

const statusOptions = (available: string, spent: T_filter_option) => [
  { value: ALL, label: "All Statuses" },
  { value: "pending", label: "Pending" },
  { value: "on_hold", label: "On Hold" },
  { value: "available", label: available },
  spent,
  { value: "cancelled", label: "Cancelled" },
  { value: "reversed", label: "Reversed" },
  { value: "rejected", label: "Rejected" },
];

/** Labels, filters and API values per program (the Flutter `isProvider` branches). */
export const REWARD_PROGRAMS: Record<T_reward_program, T_program_config> = {
  provider: {
    walletType: "provider_rewards",
    transactionsPath: PATHS.providerWalletTransactions,
    rewardsPath: PATHS.providerReferrals,
    tabs: {
      rewards: "Reward History",
      transactions: "Transactions",
      referred: "Referred Providers",
    },
    shortTabs: {
      rewards: "Reward History",
      transactions: "Transactions",
      referred: "Referred Providers",
    },
    rewardHistoryTitle: "Reward History",
    rewardDialogTitle: "Your Reward History",
    rewardDialogDescription: "Registration and referral rewards you have earned.",
    ledgerTitle: "Ledger Transactions",
    ledgerPageTitle: "Wallet Ledger Transactions",
    referredTitle: "Your Referred Providers",
    referredEmptyTitle: "No referred providers yet",
    referredEmptyMessage: "Share your referral link above to earn rewards!",
    referredNoun: "providers",
    spentLabel: "Withdrawn Total",
    spentSubtitle: "Transferred to bank",
    availableSubtitle: "Available to withdraw",
    fallbackRegistrationReward: 0,
    fallbackReferralReward: 0,
    fallbackThreshold: 0,
    registrationText: (threshold, reward) =>
      `Complete tasks worth ${threshold} combined to unlock your ${reward} registration reward.`,
    registrationDoneText: (threshold, reward) =>
      `Congratulations! You completed tasks worth ${threshold} and unlocked your ${reward} registration reward.`,
    shareMessage: (code, link, reward) =>
      `🚀 Join Taskora as a Provider! Use my referral code ${code} and earn $${reward} reward after completing your first job. Sign up: ${link}`,
    shareBySms: false,
    rewardStatusOptions: statusOptions("Withdrawable", {
      value: "withdrawn",
      label: "Withdrawn",
    }),
    rewardTypeOptions: [
      { value: ALL, label: "All Reward Types" },
      { value: "provider_registration_reward", label: "Registration Reward" },
      { value: "provider_referral_reward", label: "Referral Reward" },
    ],
    transactionTypeOptions: [
      { value: ALL, label: "All Transaction Types" },
      { value: "registration_reward", label: "Registration Reward" },
      { value: "provider_referral_reward", label: "Referral Reward" },
      { value: "provider_withdrawal", label: "Provider Withdrawal" },
      ...COMMON_TRANSACTION_TYPES,
    ],
  },
  seeker: {
    walletType: "seeker_cashback",
    transactionsPath: PATHS.seekerWalletTransactions,
    rewardsPath: PATHS.seekerWallet,
    tabs: {
      rewards: "Reward & Cashback Activity",
      transactions: "Transactions",
      referred: "Refer Friends & Family (FnF)",
    },
    shortTabs: {
      rewards: "Rewards",
      transactions: "Transactions",
      referred: "Refer FnF",
    },
    rewardHistoryTitle: "Cashback History",
    rewardDialogTitle: "Your Cashback & Rewards",
    rewardDialogDescription:
      "Registration and referral cashback you have earned.",
    ledgerTitle: "Cashback Ledger",
    ledgerPageTitle: "Cashback Ledger Transactions",
    referredTitle: "Referred Friends & Family",
    referredEmptyTitle: "No referred friends yet",
    referredEmptyMessage:
      "Share your referral link to earn rewards when they join and book services!",
    referredNoun: "friends",
    spentLabel: "Redeemed Total",
    spentSubtitle: "Used as credit",
    availableSubtitle: "Available to redeem",
    fallbackRegistrationReward: 15,
    fallbackReferralReward: 15,
    fallbackThreshold: 100,
    registrationText: (threshold, reward) =>
      `Complete verified tasks worth ${threshold} combined to earn ${reward} cashback.`,
    registrationDoneText: (threshold, reward) =>
      `Congratulations! You completed verified tasks worth ${threshold} and earned ${reward} cashback.`,
    shareMessage: (code, link, reward) =>
      `🎉 Join Taskora and get $${reward} cashback! Use my referral code ${code} when you sign up and complete your first task. Sign up here: ${link}`,
    shareBySms: true,
    rewardStatusOptions: statusOptions("Available", {
      value: "redeemed",
      label: "Redeemed",
    }),
    rewardTypeOptions: [
      { value: ALL, label: "All Cashback Types" },
      { value: "seeker_first_task_cashback", label: "Registration Cashback" },
      { value: "seeker_referral_cashback", label: "Referral Cashback" },
    ],
    transactionTypeOptions: [
      { value: ALL, label: "All Transaction Types" },
      { value: "seeker_first_task_cashback", label: "First Task Cashback" },
      { value: "seeker_referral_cashback", label: "Referral Cashback" },
      { value: "cashback_reservation", label: "Cashback Reservation" },
      { value: "cashback_reservation_release", label: "Reservation Release" },
      { value: "cashback_redemption", label: "Cashback Redemption" },
      ...COMMON_TRANSACTION_TYPES,
    ],
  },
};
