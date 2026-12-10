/** Referral programs: providers earn cash, seekers earn cashback credit. */
export type T_referral_program = "provider" | "seeker";

/** Inclusive range of local days, "yyyy-mm-dd". */
export type T_referral_range = { from: string; to: string };

export type T_amount_count = { amount: number; count: number };

/** GET /admin/referrals/overview */
export type T_referral_overview = {
  referrals: {
    total: number;
    qualified: number;
    registered: number;
    rejected: number;
    fraudFlagged: number;
  };
  rewardsByStatus: {
    onHold: T_amount_count;
    available: T_amount_count;
    reversed: T_amount_count;
  };
  cashbackRedeemed: T_amount_count;
  withdrawalsPaid: T_amount_count;
  openFraudFlags: number;
  openDisputes: number;
};

/** GET /admin/referrals/revenue-report — amounts in dollars. */
export type T_referral_revenue_report = {
  currency: string;
  grossTransactionVolume: number;
  grossPlatformFee: number;
  gstCollected: number;
  cashbackRedeemed: number;
  withdrawalsPaid: number;
  realizedRewardCost: number;
  pendingRewardLiability: number;
  availableRewardLiability: number;
  rewardsReversed: number;
  netPlatformRevenue: number;
};

/** GET /admin/referrals/reports — a generated CSV file. */
export type T_referral_report_file = {
  filename: string;
  mimeType: string;
  contentBase64: string;
  rowCount: number;
};

export type T_referral_report_query = T_referral_range & {
  /** Omitted for both programs. */
  program?: T_referral_program;
};

/** Lifecycle of a referral connection. */
export type T_referral_status =
  | "registered"
  | "qualified"
  | "rejected"
  | "fraud_flagged";

/** One side of a referral (the inviter or the new user). */
export type T_referral_party = {
  id: string;
  email: string;
  role: string;
  /** Full name, or `undefined` when the user has no profile yet. */
  name?: string;
  referralCode?: string;
  phone?: string;
  /** "Suburb, STATE 1234" when known. */
  location?: string;
};

export type T_admin_referral = {
  id: string;
  createdAt: string;
  updatedAt: string;
  referralCode: string;
  /** Channel, e.g. "link". */
  source: string;
  status: string;
  rejectionReason?: string;
  registeredAt?: string;
  qualifiedAt?: string;
  referrerRole?: string;
  referredRole?: string;
  referrer?: T_referral_party;
  referred?: T_referral_party;
};

export type T_admin_referrals_page = {
  items: T_admin_referral[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

export type T_admin_referrals_query = {
  page: number;
  limit: number;
  program?: T_referral_program;
  status?: T_referral_status;
  search?: string;
  /** "yyyy-mm-dd" */
  from?: string;
  to?: string;
};

export type T_reward_status =
  | "pending"
  | "on_hold"
  | "available"
  | "redeemed"
  | "withdrawn"
  | "cancelled"
  | "reversed"
  | "rejected";

export type T_reward_type =
  | "provider_registration_reward"
  | "provider_referral_reward"
  | "seeker_first_task_cashback"
  | "seeker_referral_cashback";

/** Owner of a reward. */
export type T_reward_user = {
  id: string;
  email: string;
  role: string;
  referralCode?: string;
  isSuspended: boolean;
};

export type T_admin_reward = {
  id: string;
  createdAt: string;
  program: string;
  rewardType: string;
  /** In dollars. */
  amount: number;
  currency: string;
  status: string;
  preHoldStatus?: string;
  thresholdAmount: number;
  qualifyingTotalAtCreation: number;
  holdingPeriodDays: number;
  availableAt?: string;
  activatedAt?: string;
  reviewedAt?: string;
  statusReason?: string;
  user?: T_reward_user;
};

export type T_admin_rewards_page = {
  items: T_admin_reward[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

export type T_admin_rewards_query = {
  page: number;
  limit: number;
  program?: T_referral_program;
  status?: T_reward_status;
  rewardType?: T_reward_type;
  from?: string;
  to?: string;
};

/** A completed job that counted towards a reward. */
export type T_reward_qualifying_job = {
  id: string;
  countedAmount: number;
  jobRef?: string;
  jobTitle?: string;
  payment?: {
    amount: number;
    platformFee: number;
    method?: string;
    invoiceUrl?: string;
  };
};

export type T_reward_fraud_flag = {
  id: string;
  rule: string;
  riskLevel: string;
  status: string;
  /** "key: value" pairs of what the rule matched. */
  details: string[];
};

/** GET /admin/referrals/rewards/:id */
export type T_admin_reward_detail = {
  reward: T_admin_reward;
  qualifyingJobs: T_reward_qualifying_job[];
  fraudFlags: T_reward_fraud_flag[];
};

export type T_reward_action = "approve" | "hold" | "reject";

export type T_wallet_type = "provider_rewards" | "seeker_cashback";
export type T_wallet_direction = "credit" | "debit";
export type T_balance_bucket = "available" | "pending" | "reserved";

/** POST /admin/wallets/:userId/adjustments */
export type T_wallet_adjustment = {
  userId: string;
  walletType: T_wallet_type;
  direction: T_wallet_direction;
  balanceBucket: T_balance_bucket;
  amount: number;
  reason: string;
};

/** A provider or seeker whose wallet an admin can adjust. */
export type T_adjustable_user = {
  id: string;
  name: string;
  /** Email, else category, else the role in words. */
  subtitle: string;
  role: T_referral_program;
};

export type T_fraud_flag_status = "open" | "cleared" | "confirmed";
export type T_risk_level = "low" | "medium" | "high" | "critical";

export type T_admin_fraud_flag = {
  id: string;
  createdAt: string;
  rule: string;
  riskLevel: string;
  status: string;
  referralId?: string;
  rewardId?: string;
  /** Fields the two accounts share, e.g. "device", "ip". */
  matchedFields: string[];
  resolutionNote?: string;
  reviewedBy?: string;
  reviewedAt?: string;
  /** The account that was flagged. */
  user?: T_reward_user;
  /** The account it collided with. */
  relatedUser?: T_reward_user;
};

export type T_admin_fraud_flags_page = {
  items: T_admin_fraud_flag[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

export type T_admin_fraud_flags_query = {
  page: number;
  limit: number;
  status?: T_fraud_flag_status;
  riskLevel?: T_risk_level;
};

/** PATCH /admin/referrals/fraud-flags/:id/review */
export type T_fraud_flag_review = {
  id: string;
  status: Exclude<T_fraud_flag_status, "open">;
  resolutionNote: string;
  /** Releases a held reward; sent when the flag is cleared. */
  unholdReward: boolean;
};

/** Values an admin can change on a referral program (PUT body). */
export type T_referral_settings_update = {
  enabled: boolean;
  /** Dollars for the new user. */
  registrationReward: number;
  /** Dollars for the referrer. */
  referralReward: number;
  minimumTaskAmount: number;
  unlimitedReferrals: boolean;
  /** `null` when referrals are unlimited. */
  maxSuccessfulReferrals: number | null;
  holdingPeriodDays: number;
  /** Seeker program only; `null` for providers. */
  cashbackUsagePercent: number | null;
  /** Provider program only. */
  withdrawalEnabled: boolean;
  eligibleTaskTypes: string[];
  requireSeekerReview: boolean;
  qualificationWindowDays: number | null;
  velocityLimit24h: number;
  /** Provider program only. */
  minimumWithdrawalAmount: number;
  programLiveFrom?: string;
};

/** GET /admin/referrals/settings/:program */
export type T_referral_settings = T_referral_settings_update & {
  program: T_referral_program;
  currency: string;
  updatedAt?: string;
};
