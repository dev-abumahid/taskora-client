import {
  ALL,
  type T_filter_option,
} from "@/components/provider-referrals/wallet-filters";
import { formatSnakeCase } from "@/lib/format";
import type {
  T_admin_reward,
  T_reward_status,
  T_reward_type,
} from "@/types/admin-referral";

export const REWARD_STATUSES: T_reward_status[] = [
  "available",
  "on_hold",
  "pending",
  "redeemed",
  "withdrawn",
  "reversed",
  "cancelled",
  "rejected",
];

const REWARD_TYPE_LABELS: Record<T_reward_type, string> = {
  provider_registration_reward: "Provider Registration",
  provider_referral_reward: "Provider Referral",
  seeker_first_task_cashback: "Seeker Task Cashback",
  seeker_referral_cashback: "Seeker Referral Cashback",
};

export const REWARD_TYPES = Object.keys(REWARD_TYPE_LABELS) as T_reward_type[];

/** "Provider Referral", or the type in words when unknown. */
export const rewardTypeLabel = (type: string) =>
  REWARD_TYPE_LABELS[type as T_reward_type] ?? formatSnakeCase(type);

export const REWARD_STATUS_OPTIONS: T_filter_option[] = [
  { value: ALL, label: "All Statuses" },
  ...REWARD_STATUSES.map((status) => ({
    value: status,
    label: formatSnakeCase(status),
  })),
];

export const REWARD_TYPE_OPTIONS: T_filter_option[] = [
  { value: ALL, label: "All Reward Types" },
  ...REWARD_TYPES.map((type) => ({
    value: type,
    label: rewardTypeLabel(type),
  })),
];

/** Approve and reject need a pending or on-hold reward; hold, a pending one. */
export function rewardActions(reward: T_admin_reward) {
  const pending = reward.status === "pending";
  const onHold = reward.status === "on_hold";
  return {
    approve: pending || onHold,
    hold: pending,
    reject: pending || onHold,
  };
}
