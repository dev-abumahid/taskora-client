import { formatSnakeCase } from "@/lib/format";
import type {
  T_referred_user,
  T_wallet_reward,
  T_wallet_transaction,
} from "@/types/wallet";

/** Badge / icon colours, all theme tokens. */
export const TONES = {
  success: "bg-success/10 text-success",
  warning: "bg-warning/10 text-warning",
  orange: "bg-brand-orange/10 text-brand-orange",
  primary: "bg-primary/10 text-primary",
  reward: "bg-reward/10 text-reward",
  gold: "bg-gold/10 text-gold",
  danger: "bg-destructive/10 text-destructive",
  muted: "bg-muted text-muted-foreground",
} as const;

export type T_tone = keyof typeof TONES;

const HEX_ID = /\b[a-f0-9]{24}\b/gi;
const UUID = /\b[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}\b/gi;

/**
 * The description without raw ids and "referral id:" noise, or "" when
 * nothing readable is left (cleanDescription in Flutter).
 */
export function cleanDescription(description: string, relatedIds: string[]) {
  let text = description.trim();
  if (!text || /^[a-f0-9]{24}$/i.test(text) || /^[0-9a-f-]{32,36}$/i.test(text))
    return "";
  for (const id of relatedIds) text = text.replaceAll(id, "");
  return text
    .replace(/(?:referral|ref)[\s_-]*id[\s:=-]*[a-f0-9]+/gi, "")
    .replace(/referral[\s:=-]+[a-f0-9]{6,}/gi, "")
    .replace(HEX_ID, "")
    .replace(UUID, "")
    .replace(/\(?\s*(?:referral|ref)[\s_-]*id[\s:=-]*\)?/gi, "")
    .replace(/\(?\s*referral[\s:=-]*\)?/gi, "")
    .replaceAll("_", " ")
    .replace(/\(\s*\)/g, "")
    .replace(/\s+/g, " ")
    .replace(/^[,\-:\s]+|[,\-:\s]+$/g, "")
    .trim();
}

/* ---------- Rewards ---------- */

const REWARD_STATUS: Record<string, { label: string; tone: T_tone }> = {
  available: { label: "Withdrawable", tone: "success" },
  on_hold: { label: "On Hold", tone: "orange" },
  pending: { label: "Pending", tone: "warning" },
  reserved: { label: "Pending", tone: "warning" },
  redeemed: { label: "Redeemed", tone: "primary" },
  withdrawn: { label: "Withdrawn", tone: "primary" },
  paid: { label: "Paid", tone: "primary" },
  reversed: { label: "Reversed", tone: "danger" },
  cancelled: { label: "Cancelled", tone: "danger" },
  rejected: { label: "Rejected", tone: "danger" },
};

export function rewardStatus(reward: T_wallet_reward) {
  const status = reward.status.toLowerCase();
  return (
    REWARD_STATUS[status] ?? {
      label: status.replaceAll("_", " ") || "Unknown",
      tone: "muted" as T_tone,
    }
  );
}

export const isRegistrationReward = (reward: T_wallet_reward) =>
  /registration|first_task/.test(reward.rewardType);

export const rewardTitle = (reward: T_wallet_reward) =>
  formatSnakeCase(reward.rewardType) || "Reward";

/* ---------- Ledger transactions ---------- */

const TRANSACTION_TITLES: Record<string, string> = {
  registration_reward: "Registration Reward",
  provider_referral_reward: "Referral Reward",
  seeker_first_task_cashback: "First Task Cashback",
  seeker_referral_cashback: "Referral Cashback",
  cashback_reservation: "Cashback Reserved",
  cashback_reservation_release: "Reservation Released",
  cashback_redemption: "Cashback Redeemed",
  provider_withdrawal: "Provider Withdrawal",
  reward_reversal: "Reward Reversal",
  refund_adjustment: "Refund Adjustment",
  admin_adjustment: "Admin Adjustment",
};

export const isCredit = (tx: T_wallet_transaction) =>
  tx.direction.toLowerCase() === "credit";

export const isReserved = (tx: T_wallet_transaction) =>
  tx.status.toLowerCase() === "reserved" ||
  tx.transactionType.toLowerCase() === "cashback_reservation";

export function transactionTitle(tx: T_wallet_transaction) {
  const type = tx.transactionType.toLowerCase();
  if (type === "reward_activation")
    return isCredit(tx) ? "Reward Activated" : "Reward Cleared";
  return (
    TRANSACTION_TITLES[type] ??
    (formatSnakeCase(tx.transactionType) || "Wallet Transaction")
  );
}

const EARNING_TYPES = new Set([
  "registration_reward",
  "provider_referral_reward",
  "seeker_first_task_cashback",
  "seeker_referral_cashback",
]);

const TYPE_STATUS: Record<string, string> = {
  cashback_reservation: "Pending",
  cashback_reservation_release: "Released",
  cashback_redemption: "Redeemed",
  reward_reversal: "Reversed",
  refund_adjustment: "Refunded",
  admin_adjustment: "Adjusted",
};

const STATUS_LABEL: Record<string, string> = {
  reserved: "Pending",
  completed: "Completed",
  pending: "Pending",
  failed: "Failed",
  reversed: "Reversed",
  cancelled: "Cancelled",
};

/** A plain-words status (userFriendlyStatus in Flutter). */
export function transactionStatus(tx: T_wallet_transaction): string {
  const type = tx.transactionType.toLowerCase();
  const status = tx.status.toLowerCase();
  if (type === "provider_withdrawal") {
    if (status === "completed") return "Withdrawn";
    if (status === "pending") return "Processing Withdrawal";
    if (status === "failed") return "Withdrawal Failed";
    return "Withdrawal";
  }
  if (type === "reward_activation")
    return isCredit(tx) ? "Available" : "Cleared from Pending";
  if (EARNING_TYPES.has(type)) {
    const bucket = tx.balanceBucket.toLowerCase();
    if (bucket === "pending") return "Pending Clearance";
    if (bucket === "available") return "Available";
    return status === "completed" ? "Earned" : "Pending";
  }
  return TYPE_STATUS[type] ?? STATUS_LABEL[status] ?? "Completed";
}

/** Colour of a transaction status, by keyword as in Flutter. */
export function transactionStatusTone(label: string): T_tone {
  const text = label.toLowerCase();
  if (/withdrawn|redeemed|released|cleared/.test(text)) return "primary";
  if (/available|earned|completed/.test(text)) return "success";
  if (/pending|processing/.test(text)) return "warning";
  if (/reserved/.test(text)) return "gold";
  if (/failed|reversed|cancelled/.test(text)) return "danger";
  return "muted";
}

/* ---------- Referred users ---------- */

const REFERRED_STATUS: Record<string, { label: string; tone: T_tone }> = {
  qualified: { label: "Qualified", tone: "success" },
  registered: { label: "Registered", tone: "warning" },
  rejected: { label: "Rejected", tone: "danger" },
  fraud_flagged: { label: "Flagged", tone: "reward" },
};

export function referredStatus(user: T_referred_user) {
  const status = user.status.toLowerCase();
  return (
    REFERRED_STATUS[status] ?? {
      label: status ? status[0].toUpperCase() + status.slice(1) : "Unknown",
      tone: "warning" as T_tone,
    }
  );
}

export const referredName = (user: T_referred_user) =>
  user.firstName || user.maskedEmail || "Referred User";

/** "$ 25" / "$ 12.50": the Flutter page's money format. */
export const dollars = (amount: number, digits = 2) =>
  `$ ${amount.toFixed(digits)}`;

/** "+$15.00" / "-$15.00" for list rows. */
export const signedDollars = (amount: number, sign: "+" | "-" | "" = "") =>
  `${sign}$${amount.toFixed(2)}`;

/** "12 Dec 2026", or `fallback` for a missing / bad date. */
export function formatDayMonthYear(value: string, fallback = "—") {
  const date = new Date(value);
  if (!value || Number.isNaN(date.getTime())) return fallback;
  return new Intl.DateTimeFormat("en-AU", {
    day: "2-digit",
    month: "short",
    year: "numeric",
  }).format(date);
}

/** "12 Dec 2026, 14:05". */
export function formatDayMonthYearTime(value: string) {
  const date = new Date(value);
  if (!value || Number.isNaN(date.getTime())) return value || "—";
  return new Intl.DateTimeFormat("en-AU", {
    day: "2-digit",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  }).format(date);
}
