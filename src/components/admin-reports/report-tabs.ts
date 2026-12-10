import type { T_admin_report_tab, T_report_action } from "@/types/admin-report";

export const REPORT_TABS: { value: T_admin_report_tab; label: string }[] = [
  { value: "pending", label: "Pending" },
  { value: "processed", label: "Processed" },
];

/** Wording of each decision's dialog. */
export const REPORT_ACTIONS: Record<
  T_report_action,
  { title: string; label: string; submit: string; destructive: boolean }
> = {
  dismiss: {
    title: "Reject Report",
    label: "Reason for rejection",
    submit: "Reject",
    destructive: true,
  },
  warn: {
    title: "Send Warning",
    label: "Warning Message",
    submit: "Send",
    destructive: false,
  },
  suspend: {
    title: "Suspend User",
    label: "Reason for suspension",
    submit: "Suspend",
    destructive: true,
  },
};
