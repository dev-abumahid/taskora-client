import type {
  T_adjustable_user,
  T_admin_reward,
  T_balance_bucket,
  T_referral_program,
  T_wallet_adjustment,
  T_wallet_direction,
} from "@/types/admin-referral";
import { ArrowDownLeft, ArrowUpRight } from "lucide-react";
import type { T_choice } from "./choice-cards";

export type WalletFormValues = {
  role: T_referral_program;
  /** Text typed into the recipient search. */
  search: string;
  user: T_adjustable_user | null;
  direction: T_wallet_direction;
  balanceBucket: T_balance_bucket;
  /** Dollars as typed, e.g. "25.00". */
  amount: string;
  reason: string;
};

export const QUICK_AMOUNTS = [10, 25, 50, 100, 250];

/** Up to two decimals. */
export const AMOUNT_PATTERN = /^\d*\.?\d{0,2}$/;

export const DIRECTION_CHOICES: T_choice[] = [
  {
    value: "credit",
    title: "Credit (+)",
    subtitle: "Add funds to wallet",
    icon: ArrowUpRight,
  },
  {
    value: "debit",
    title: "Debit (-)",
    subtitle: "Deduct funds from wallet",
    icon: ArrowDownLeft,
  },
];

export const BUCKET_CHOICES: T_choice[] = [
  { value: "available", title: "Available", subtitle: "Ready for payout" },
  { value: "pending", title: "Pending", subtitle: "Vesting hold" },
  { value: "reserved", title: "Reserved", subtitle: "Locked / escrow" },
];

export const walletTypeOf = (role: T_referral_program) =>
  role === "provider" ? "provider_rewards" : "seeker_cashback";

/** The reward's owner, ready to adjust; `null` when it has none. */
export function rewardOwner(reward: T_admin_reward): T_adjustable_user | null {
  const user = reward.user;
  if (!user) return null;
  return {
    id: user.id,
    name: user.email.split("@")[0] || user.email,
    subtitle: user.email,
    role: user.role.toLowerCase() === "seeker" ? "seeker" : "provider",
  };
}

export function walletFormDefaults(
  user: T_adjustable_user | null,
): WalletFormValues {
  return {
    role: user?.role ?? "provider",
    search: "",
    user,
    direction: "credit",
    balanceBucket: "available",
    amount: "",
    reason: "",
  };
}

export const toWalletAdjustment = (
  values: WalletFormValues & { user: T_adjustable_user },
): T_wallet_adjustment => ({
  userId: values.user.id,
  walletType: walletTypeOf(values.role),
  direction: values.direction,
  balanceBucket: values.balanceBucket,
  amount: Number(values.amount),
  reason: values.reason.trim(),
});
