import type { T_provider_report_item, T_report_reason } from "@/types/report";

export const REPORT_REASONS: { label: string; value: T_report_reason }[] = [
  { label: "Abuse", value: "abuse" },
  { label: "Fraud", value: "fraud" },
  { label: "Spam", value: "spam" },
  { label: "Harassment", value: "harassment" },
  { label: "Suspicious Activity", value: "suspicious_activity" },
  { label: "Other", value: "other" },
];

export const REPORT_REASON_LABELS: Record<T_report_reason, string> = {
  abuse: "Abuse",
  fraud: "Fraud",
  spam: "Spam",
  harassment: "Harassment",
  suspicious_activity: "Suspicious Activity",
  other: "Other",
};

/** Temporary dummy reports until the fetch-my-reports API is available. */
export const DUMMY_PROVIDER_REPORTS: T_provider_report_item[] = [
  {
    id: "rep-001",
    subjectUserName: "Liam Carter",
    reportKind: "spam",
    description:
      "Repeatedly sent unrelated promotional links after booking inquiry.",
    status: "pending",
    createdAt: "2026-12-05T10:30:00Z",
  },
  {
    id: "rep-002",
    subjectUserName: "Olivia Bennett",
    reportKind: "suspicious_activity",
    description:
      "Requested off-platform payment outside Taskora's escrow system.",
    status: "reviewed",
    createdAt: "2026-12-01T14:15:00Z",
  },
];
