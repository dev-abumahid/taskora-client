import type {
  T_referral_settings,
  T_admin_fraud_flag,
  T_admin_fraud_flags_page,
  T_admin_reward,
  T_admin_reward_detail,
  T_admin_rewards_page,
  T_reward_fraud_flag,
  T_reward_qualifying_job,
  T_reward_user,
  T_admin_referral,
  T_admin_referrals_page,
  T_amount_count,
  T_referral_party,
  T_referral_overview,
  T_referral_report_file,
  T_referral_revenue_report,
} from "@/types/admin-referral";

type RawRecord = Record<string, unknown>;

export const record = (value: unknown): RawRecord =>
  typeof value === "object" && value !== null && !Array.isArray(value)
    ? (value as RawRecord)
    : {};

/** A number from a number or numeric string, else `fallback`. */
export const num = (value: unknown, fallback = 0) => {
  const parsed = typeof value === "string" ? Number(value) : value;
  return typeof parsed === "number" && Number.isFinite(parsed)
    ? parsed
    : fallback;
};

export const text = (value: unknown) =>
  typeof value === "string" || typeof value === "number"
    ? String(value).trim()
    : "";

export const optional = (value: unknown) => text(value) || undefined;

const amountCount = (value: unknown): T_amount_count => {
  const raw = record(value);
  return { amount: num(raw.amount), count: num(raw.count) };
};

export function toReferralOverview(raw: unknown): T_referral_overview {
  const data = record(raw);
  const referrals = record(data.referrals);
  const rewards = record(data.rewardsByStatus);
  return {
    referrals: {
      total: num(referrals.total_referrals),
      qualified: num(referrals.qualified_referrals),
      registered: num(referrals.registered_referrals),
      rejected: num(referrals.rejected_referrals),
      fraudFlagged: num(referrals.fraud_flagged_referrals),
    },
    rewardsByStatus: {
      onHold: amountCount(rewards.on_hold),
      available: amountCount(rewards.available),
      reversed: amountCount(rewards.reversed),
    },
    cashbackRedeemed: amountCount(data.cashbackRedeemed),
    withdrawalsPaid: amountCount(data.withdrawalsPaid),
    openFraudFlags: num(data.openFraudFlags),
    openDisputes: num(data.openDisputes),
  };
}

export function toReferralRevenueReport(
  raw: unknown,
): T_referral_revenue_report {
  const data = record(raw);
  return {
    currency: text(data.currency) || "AUD",
    grossTransactionVolume: num(data.grossTransactionVolume),
    grossPlatformFee: num(data.grossPlatformFee),
    gstCollected: num(data.gstCollected),
    cashbackRedeemed: num(data.cashbackRedeemed),
    withdrawalsPaid: num(data.withdrawalsPaid),
    realizedRewardCost: num(data.realizedRewardCost),
    pendingRewardLiability: num(data.pendingRewardLiability),
    availableRewardLiability: num(data.availableRewardLiability),
    rewardsReversed: num(data.rewardsReversed),
    netPlatformRevenue: num(data.netPlatformRevenue),
  };
}

export function toReferralReportFile(raw: unknown): T_referral_report_file {
  const data = record(raw);
  return {
    filename: text(data.filename) || "referral-report.csv",
    mimeType: text(data.mimeType) || "text/csv",
    contentBase64: text(data.contentBase64),
    rowCount: num(data.rowCount),
  };
}

function toReferralParty(raw: unknown): T_referral_party | undefined {
  const user = record(raw);
  if (!text(user.id) && !text(user.email)) return undefined;
  const profile = record(user.profile);
  const name = [text(profile.firstName), text(profile.lastName)]
    .filter(Boolean)
    .join(" ");
  const place = [text(profile.suburb), text(profile.state)]
    .filter(Boolean)
    .join(", ");
  const location = [place, text(profile.postcode)].filter(Boolean).join(" ");
  return {
    id: text(user.id),
    email: text(user.email),
    role: text(user.role),
    name: name || undefined,
    referralCode: optional(user.referralCode),
    phone: optional(profile.phone),
    location: location || undefined,
  };
}

export function toAdminReferral(raw: unknown): T_admin_referral {
  const data = record(raw);
  return {
    id: text(data.id),
    createdAt: text(data.createdAt),
    updatedAt: text(data.updatedAt),
    referralCode: text(data.referralCode),
    source: text(data.source) || "link",
    status: text(data.status) || "registered",
    rejectionReason: optional(data.rejectionReason),
    registeredAt: optional(data.registeredAt),
    qualifiedAt: optional(data.qualifiedAt),
    referrerRole: optional(data.referrerRole),
    referredRole: optional(data.referredRole),
    referrer: toReferralParty(data.referrer),
    referred: toReferralParty(data.referred),
  };
}

/** `{items, total, page, limit, totalPages}` with a mapper for the items. */
export function toPage<T>(
  raw: unknown,
  page: number,
  limit: number,
  map: (item: unknown) => T,
) {
  const data = record(raw);
  const items = Array.isArray(data.items) ? data.items.map(map) : [];
  return {
    items,
    total: num(data.total, items.length),
    page: num(data.page, page),
    limit: num(data.limit, limit),
    totalPages: Math.max(num(data.totalPages, 1), 1),
  };
}

export const toAdminReferralsPage = (
  raw: unknown,
  page: number,
  limit: number,
): T_admin_referrals_page => toPage(raw, page, limit, toAdminReferral);

/** GET /admin/referrals/:id returns the referral, or `{referral}`. */
export function toAdminReferralDetail(raw: unknown): T_admin_referral {
  const data = record(raw);
  return toAdminReferral(data.referral ?? data);
}

function toRewardUser(raw: unknown): T_reward_user | undefined {
  const user = record(raw);
  if (!text(user.id)) return undefined;
  return {
    id: text(user.id),
    email: text(user.email),
    role: text(user.role),
    referralCode: optional(user.referralCode),
    isSuspended: user.isSuspended === true,
  };
}

export function toAdminReward(raw: unknown): T_admin_reward {
  const data = record(raw);
  return {
    id: text(data.id),
    createdAt: text(data.createdAt),
    program: text(data.program) || "provider",
    rewardType: text(data.rewardType),
    amount: num(data.amount),
    currency: text(data.currency) || "AUD",
    status: text(data.status) || "pending",
    preHoldStatus: optional(data.preHoldStatus),
    thresholdAmount: num(data.thresholdAmount),
    qualifyingTotalAtCreation: num(data.qualifyingTotalAtCreation),
    holdingPeriodDays: num(data.holdingPeriodDays),
    availableAt: optional(data.availableAt),
    activatedAt: optional(data.activatedAt),
    reviewedAt: optional(data.reviewedAt),
    statusReason: optional(data.statusReason),
    user: toRewardUser(data.user),
  };
}

export const toAdminRewardsPage = (
  raw: unknown,
  page: number,
  limit: number,
): T_admin_rewards_page => toPage(raw, page, limit, toAdminReward);

function toQualifyingJob(raw: unknown): T_reward_qualifying_job {
  const data = record(raw);
  const job = record(data.job);
  const payment = data.payment ? record(data.payment) : undefined;
  return {
    id: text(data.id),
    countedAmount: num(data.countedAmount),
    jobRef: optional(job.jobRef),
    jobTitle: optional(job.title),
    payment: payment && {
      amount: num(payment.amount),
      platformFee: num(payment.platformFee),
      method: optional(payment.method),
      invoiceUrl: optional(payment.hostedInvoiceUrl),
    },
  };
}

function toRewardFraudFlag(raw: unknown): T_reward_fraud_flag {
  const data = record(raw);
  return {
    id: text(data.id),
    rule: text(data.rule) || "unknown",
    riskLevel: text(data.riskLevel) || "medium",
    status: text(data.status) || "open",
    details: Object.entries(record(data.details)).map(
      ([key, value]) =>
        `${key}: ${typeof value === "object" ? JSON.stringify(value) : String(value)}`,
    ),
  };
}

const list = <T>(raw: unknown, map: (item: unknown) => T) =>
  Array.isArray(raw) ? raw.map(map) : [];

export function toAdminRewardDetail(raw: unknown): T_admin_reward_detail {
  const data = record(raw);
  return {
    reward: toAdminReward(data.reward),
    qualifyingJobs: list(data.qualifyingJobs, toQualifyingJob),
    fraudFlags: list(data.fraudFlags, toRewardFraudFlag),
  };
}

export function toAdminFraudFlag(raw: unknown): T_admin_fraud_flag {
  const data = record(raw);
  const details = record(data.details);
  const fields = [
    text(details.matchedField).trim(),
    ...(Array.isArray(details.matchedFields)
      ? details.matchedFields.map((field) => String(field).trim())
      : []),
  ].filter(Boolean);
  return {
    id: text(data.id),
    createdAt: text(data.createdAt),
    rule: text(data.rule),
    riskLevel: text(data.riskLevel) || "medium",
    status: text(data.status) || "open",
    referralId: optional(data.referralId),
    rewardId: optional(data.rewardId),
    matchedFields: [...new Set(fields)],
    resolutionNote: optional(details.resolutionNote),
    reviewedBy: optional(data.reviewedBy),
    reviewedAt: optional(data.reviewedAt),
    user: toRewardUser(data.user),
    relatedUser: toRewardUser(data.relatedUser),
  };
}

export const toAdminFraudFlagsPage = (
  raw: unknown,
  page: number,
  limit: number,
): T_admin_fraud_flags_page => toPage(raw, page, limit, toAdminFraudFlag);

/** A number, or `null` when missing / not numeric. */
const nullableNum = (value: unknown) => {
  const parsed = num(value, Number.NaN);
  return Number.isNaN(parsed) ? null : parsed;
};

const bool = (value: unknown, fallback: boolean) =>
  typeof value === "boolean" ? value : fallback;

/** Settings of one program, with the Flutter app's defaults. */
export function toReferralSettings(
  raw: unknown,
  program: T_referral_settings["program"],
): T_referral_settings {
  const data = record(raw);
  const taskTypes = Array.isArray(data.eligibleTaskTypes)
    ? data.eligibleTaskTypes.map(String).filter(Boolean)
    : [];
  return {
    program,
    currency: text(data.currency) || "AUD",
    updatedAt: optional(data.updatedAt),
    enabled: bool(data.enabled, true),
    registrationReward: num(data.registrationReward),
    referralReward: num(data.referralReward),
    minimumTaskAmount: num(data.minimumTaskAmount, 100),
    unlimitedReferrals: bool(data.unlimitedReferrals, true),
    maxSuccessfulReferrals: nullableNum(data.maxSuccessfulReferrals),
    holdingPeriodDays: num(data.holdingPeriodDays, 7),
    cashbackUsagePercent: nullableNum(data.cashbackUsagePercent),
    withdrawalEnabled: bool(data.withdrawalEnabled, false),
    eligibleTaskTypes: taskTypes.length ? taskTypes : ["bidding_single_task"],
    requireSeekerReview: bool(data.requireSeekerReview, false),
    qualificationWindowDays: nullableNum(data.qualificationWindowDays),
    velocityLimit24h: num(data.velocityLimit24h, 10),
    minimumWithdrawalAmount: num(data.minimumWithdrawalAmount),
    programLiveFrom: optional(data.programLiveFrom),
  };
}
