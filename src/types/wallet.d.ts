/** Shape of the provider's Rewards & Referrals (wallet) APIs. */

export type T_program_rules = {
  registrationReward: number;
  referralReward: number;
  minimumTaskAmount: number;
  currency: string;
};

/** GET /wallet/summary. */
export type T_wallet_summary = {
  availableBalance: number;
  pendingBalance: number;
  reservedBalance: number;
  withdrawnTotal: number;
  /** Cashback spent on payments (seeker wallet). */
  redeemedTotal: number;
  reversedTotal: number;
  currency: string;
  withdrawalEnabled: boolean;
  minimumWithdrawalAmount: number;
};

/** GET /referrals/me/progress: progress towards the registration reward. */
export type T_referral_progress = {
  minimum: number;
  remaining: number;
  qualified: boolean;
};

/** GET /referrals/me. */
export type T_referral_summary = {
  shareLink: string;
  referralCode: string;
  programRules: T_program_rules;
  wallet: T_wallet_summary;
  progress: T_referral_progress;
};

export type T_wallet_reward = {
  id: string;
  rewardType: string;
  amount: number;
  currency: string;
  status: string;
  statusReason: string;
  description: string;
  /** Ids the description may mention; stripped before showing it. */
  relatedIds: string[];
  createdAt: string;
};

export type T_wallet_transaction = {
  id: string;
  transactionType: string;
  direction: string;
  balanceBucket: string;
  amount: number;
  currency: string;
  status: string;
  description: string;
  relatedIds: string[];
  createdAt: string;
};

export type T_referred_user_status =
  | "registered"
  | "qualified"
  | "rejected"
  | "fraud_flagged";

export type T_referred_user = {
  id: string;
  status: string;
  referredRole: string;
  registeredAt: string;
  firstName: string;
  maskedEmail: string;
  rewardEarned: number;
};

export type T_paged<T> = {
  items: T[];
  total: number;
  page: number;
  totalPages: number;
};

/** ISO bounds of a date filter. */
export type T_date_bounds = { from?: string; to?: string };

export type T_wallet_rewards_args = T_date_bounds & {
  /** provider (default) or seeker. */
  program?: string;
  page: number;
  limit: number;
  status?: string;
  rewardType?: string;
};

export type T_wallet_transactions_args = T_date_bounds & {
  /** provider_rewards (default) or seeker_cashback. */
  walletType?: string;
  page: number;
  limit: number;
  transactionType?: string;
};

export type T_referred_users_args = T_date_bounds & {
  /** provider (default) or seeker. */
  program?: string;
  page: number;
  limit: number;
  status?: string;
  search?: string;
};

export type T_referral_invite = { email: string; message?: string };

/** GET /wallet/withdrawals item (ProviderWithdrawalItem in Flutter). */
export type T_wallet_withdrawal = {
  id: string;
  createdAt: string;
  amount: number;
  currency: string;
  status: string;
  stripeTransferId?: string;
  failureReason?: string;
};

export type T_wallet_withdrawals_args = {
  page: number;
  limit: number;
};

export type T_withdrawal_request = {
  amount: number;
};
