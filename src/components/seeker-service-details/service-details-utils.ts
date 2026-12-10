import { formatSnakeCase } from "@/lib/format";
import type {
  T_frequency,
  T_hours_period,
  T_service_detail,
  T_service_duration,
} from "@/types/seeker";

/**
 * Where a service is in its life cycle (_mapStatusToStep in Flutter):
 * 1 open for bids, 2 provider selected, 3 in progress, 5 completed,
 * 0 anything else (cancelled, awaiting cancellation, …).
 */
export function stepOf(status: string) {
  switch (status.toLowerCase()) {
    case "posted":
    case "bidding":
      return 1;
    case "selected":
      return 2;
    case "in_progress":
      return 3;
    case "completed":
      return 5;
    default:
      return 0;
  }
}

/** Cancelled services (or ones waiting to be) offer no edits or actions. */
export function isCancelled(status: string) {
  return status === "cancelled" || status === "cancellation_awaiting";
}

export const DURATION_OPTIONS: { value: T_service_duration; label: string }[] =
  [
    { value: "single_task", label: "Single Task" },
    { value: "1_month", label: "1 Month" },
    { value: "3_months", label: "3 Months" },
    { value: "6_months", label: "6 Months" },
  ];

/** Days a long-term service runs for, to fill in its end date. */
export const DURATION_DAYS: Record<T_service_duration, number> = {
  single_task: 0,
  "1_month": 30,
  "3_months": 90,
  "6_months": 180,
};

export const FREQUENCY_OPTIONS: { value: T_frequency; label: string }[] = [
  { value: "daily", label: "Daily" },
  { value: "custom", label: "Custom" },
];

export const PERIOD_OPTIONS: { value: T_hours_period; label: string }[] = [
  { value: "weekly", label: "Weekly" },
  { value: "fortnightly", label: "Fortnightly" },
  { value: "monthly", label: "Monthly" },
];

export const WEEK_DAYS = [
  "monday",
  "tuesday",
  "wednesday",
  "thursday",
  "friday",
  "saturday",
  "sunday",
] as const;

export function durationLabel(duration: string | null | undefined) {
  const option = DURATION_OPTIONS.find((item) => item.value === duration);
  if (option) return option.label;
  if (duration === "3_month") return "3 Months";
  if (duration === "6_month") return "6 Months";
  return formatSnakeCase(duration) || "N/A";
}

/**
 * The price under the details and what it means (BudgetStatusColumn in
 * Flutter): nothing while posted, the top bid while bidding, the accepted
 * offer once a provider is chosen.
 */
export function budgetStatusOf(service: T_service_detail) {
  switch (service.status) {
    case "posted":
      return null;
    case "bidding":
      return { price: service.topBidPrice ?? null, label: "Top Bid" };
    case "selected":
    case "in_progress":
    case "completed":
      return {
        price: service.acceptedOfferPrice ?? null,
        label: "Offer Accepted",
      };
    default:
      return {
        price: service.topBidPrice ?? null,
        label: formatSnakeCase(service.status),
      };
  }
}

/** "YYYY-MM-DD" in local time, for `<input type="date">` and the API. */
export function toDateInput(date: Date) {
  const pad = (value: number) => String(value).padStart(2, "0");
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

export function addDays(dateInput: string, days: number) {
  const date = new Date(`${dateInput}T00:00:00`);
  date.setDate(date.getDate() + days);
  return toDateInput(date);
}

/** "9:5:00" or "09:05:00" → "09:05" (fallback when missing). */
export function toTimeInput(
  value: string | null | undefined,
  fallback: string,
) {
  if (!value?.includes(":")) return fallback;
  return value
    .split(":")
    .slice(0, 2)
    .map((part) => part.trim().padStart(2, "0"))
    .join(":");
}

/** Saves a base64 PDF through a temporary link. */
export function downloadBase64Pdf(base64: string, filename: string) {
  const bytes = Uint8Array.from(atob(base64), (char) => char.charCodeAt(0));
  const url = URL.createObjectURL(
    new Blob([bytes], { type: "application/pdf" }),
  );
  const link = document.createElement("a");
  link.href = url;
  link.download = filename;
  link.click();
  URL.revokeObjectURL(url);
}
