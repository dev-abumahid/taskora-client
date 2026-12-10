import {
  ALL,
  type T_filter_option,
} from "@/components/provider-referrals/wallet-filters";
import type { T_fraud_flag_status, T_risk_level } from "@/types/admin-referral";

export const FLAG_STATUSES: T_fraud_flag_status[] = [
  "open",
  "cleared",
  "confirmed",
];

export const RISK_LEVELS: T_risk_level[] = [
  "low",
  "medium",
  "high",
  "critical",
];

export const FLAG_STATUS_OPTIONS: T_filter_option[] = [
  { value: ALL, label: "All Statuses" },
  { value: "open", label: "Open / Pending" },
  { value: "cleared", label: "Cleared" },
  { value: "confirmed", label: "Confirmed Fraud" },
];

export const RISK_LEVEL_OPTIONS: T_filter_option[] = [
  { value: ALL, label: "All Risk Levels" },
  { value: "low", label: "Low Risk" },
  { value: "medium", label: "Medium Risk" },
  { value: "high", label: "High Risk" },
  { value: "critical", label: "Critical Risk" },
];

/** "SHARED DEVICE" from "shared_device". */
export const ruleLabel = (rule: string) =>
  rule.replaceAll("_", " ").toUpperCase() || "UNKNOWN";
