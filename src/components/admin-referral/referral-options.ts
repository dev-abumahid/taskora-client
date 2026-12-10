import {
  ALL,
  type T_filter_option,
} from "@/components/provider-referrals/wallet-filters";
import type {
  T_referral_program,
  T_referral_status,
} from "@/types/admin-referral";

export const PROGRAMS: T_referral_program[] = ["provider", "seeker"];

export const REFERRAL_STATUSES: T_referral_status[] = [
  "registered",
  "qualified",
  "rejected",
  "fraud_flagged",
];

export const PROGRAM_OPTIONS: T_filter_option[] = [
  { value: ALL, label: "All Programs" },
  { value: "provider", label: "Provider Program" },
  { value: "seeker", label: "Seeker Program" },
];

export const REFERRAL_STATUS_OPTIONS: T_filter_option[] = [
  { value: ALL, label: "All Statuses" },
  { value: "registered", label: "Registered" },
  { value: "qualified", label: "Qualified" },
  { value: "rejected", label: "Rejected" },
  { value: "fraud_flagged", label: "Fraud Flagged" },
];

/** `value` when it is one of `allowed`, else `undefined`. */
export const oneOf = <T extends string>(
  allowed: readonly T[],
  value: string | null,
) => allowed.find((item) => item === value);
