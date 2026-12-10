/** Radix Select can't use "" as a value, so "all" stands for no filter. */
export const ALL = "all";

export type T_filter_option = { value: string; label: string };

/** `undefined` for "all", so the API gets no filter. */
export const filterParam = (value: string) =>
  value === ALL ? undefined : value;

/** Filter options of the Flutter dialogs, provider program. */
export const REWARD_STATUS_OPTIONS: T_filter_option[] = [
  { value: ALL, label: "All Statuses" },
  { value: "pending", label: "Pending" },
  { value: "on_hold", label: "On Hold" },
  { value: "available", label: "Withdrawable" },
  { value: "withdrawn", label: "Withdrawn" },
  { value: "cancelled", label: "Cancelled" },
  { value: "reversed", label: "Reversed" },
  { value: "rejected", label: "Rejected" },
];

export const REWARD_TYPE_OPTIONS: T_filter_option[] = [
  { value: ALL, label: "All Reward Types" },
  { value: "provider_registration_reward", label: "Registration Reward" },
  { value: "provider_referral_reward", label: "Referral Reward" },
];

export const TRANSACTION_TYPE_OPTIONS: T_filter_option[] = [
  { value: ALL, label: "All Transaction Types" },
  { value: "registration_reward", label: "Registration Reward" },
  { value: "provider_referral_reward", label: "Referral Reward" },
  { value: "provider_withdrawal", label: "Provider Withdrawal" },
  { value: "reward_activation", label: "Reward Activation" },
  { value: "reward_reversal", label: "Reward Reversal" },
  { value: "refund_adjustment", label: "Refund Adjustment" },
  { value: "admin_adjustment", label: "Admin Adjustment" },
];

export const REFERRED_STATUS_OPTIONS: T_filter_option[] = [
  { value: ALL, label: "All Statuses" },
  { value: "registered", label: "Registered" },
  { value: "qualified", label: "Qualified" },
  { value: "rejected", label: "Rejected" },
  { value: "fraud_flagged", label: "Fraud Flagged" },
];

/** Preview cards show the latest 5; dialogs page by 10 (referred: 20). */
export const PREVIEW_LIMIT = 5;
export const DIALOG_LIMIT = 10;
export const REFERRED_DIALOG_LIMIT = 20;
