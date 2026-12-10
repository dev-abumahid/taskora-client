import type { T_verification_rejection_reason } from "@/types/admin";

const STEP_TITLES: Record<string, string> = {
  BUSINESS: "Australian Registration Document",
  IDENTITY: "Identity Document",
  SELFIE: "Real Time Selfie",
  RIGHT_TO_WORK: "Work Authorization",
  POLICE_CHECK: "National Crime Check",
};

export function stepTitle(stepType: string) {
  return STEP_TITLES[stepType] ?? stepType;
}

export const REJECTION_REASONS: {
  value: T_verification_rejection_reason;
  label: string;
}[] = [
  { value: "INCOMPLETE_DOCUMENTS", label: "Incomplete documents" },
  { value: "DOCUMENT_NOT_VALID", label: "Document not valid" },
  { value: "SUSPECTED_FRAUD", label: "Suspected fraud" },
  { value: "OTHER", label: "Other" },
];

/** "DOCUMENT_NOT_VALID" → "Document not valid"; unknown codes as sent. */
export function rejectionReasonLabel(reason: string) {
  return REJECTION_REASONS.find((r) => r.value === reason)?.label ?? reason;
}
