import type { T_booking_status } from "@/types/booking";

export type BookingTab = "all" | T_booking_status;

export const BOOKING_TABS: { value: BookingTab; label: string }[] = [
  { value: "all", label: "All" },
  { value: "pending", label: "Pending" },
  { value: "processed", label: "Processed" },
];

export const isBookingTab = (value: string | null): value is BookingTab =>
  BOOKING_TABS.some((tab) => tab.value === value);

/** "1 Month", "3 Months" or "N/A". */
export function durationLabel(months: number | undefined) {
  if (months === undefined) return "N/A";
  return months === 1 ? "1 Month" : `${months} Months`;
}
