/** Radix Select can't use "" as a value, so "all" stands for no filter. */
export const ALL = "all";

export type T_filter_option = { value: string; label: string };

/** `undefined` for "all", so the API gets no filter. */
export const filterParam = (value: string) =>
  value === ALL ? undefined : value;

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
