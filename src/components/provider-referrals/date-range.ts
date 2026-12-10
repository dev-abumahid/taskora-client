import type { T_date_bounds } from "@/types/wallet";

/** Inclusive range of local days, "yyyy-mm-dd". */
export type T_date_range = { from: string; to: string };

const pad = (value: number) => String(value).padStart(2, "0");

export const toDay = (date: Date) =>
  `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;

const daysAgo = (days: number) => {
  const date = new Date();
  date.setDate(date.getDate() - days);
  return date;
};

/** Quick presets of the Flutter date dialog. */
export function datePresets(): { label: string; range: T_date_range }[] {
  const now = new Date();
  const today = toDay(now);
  const yesterday = toDay(daysAgo(1));
  const monthStart = new Date(now.getFullYear(), now.getMonth(), 1);
  const lastMonthStart = new Date(now.getFullYear(), now.getMonth() - 1, 1);
  const lastMonthEnd = new Date(now.getFullYear(), now.getMonth(), 0);
  return [
    { label: "Today", range: { from: today, to: today } },
    { label: "Yesterday", range: { from: yesterday, to: yesterday } },
    { label: "Last 7 Days", range: { from: toDay(daysAgo(6)), to: today } },
    { label: "Last 30 Days", range: { from: toDay(daysAgo(29)), to: today } },
    { label: "This Month", range: { from: toDay(monthStart), to: today } },
    {
      label: "Last Month",
      range: { from: toDay(lastMonthStart), to: toDay(lastMonthEnd) },
    },
  ];
}

/** API bounds: start of the first day to the end of the last, in UTC. */
export const toBounds = (range: T_date_range | null): T_date_bounds =>
  range
    ? { from: `${range.from}T00:00:00.000Z`, to: `${range.to}T23:59:59.999Z` }
    : {};

const SHORT = new Intl.DateTimeFormat("en-AU", {
  day: "2-digit",
  month: "short",
  year: "numeric",
});

/** "01 Dec 2026 – 10 Dec 2026". */
export function formatRange(range: T_date_range) {
  const [from, to] = [range.from, range.to].map((day) =>
    SHORT.format(new Date(`${day}T00:00:00`)),
  );
  return from === to ? from : `${from} – ${to}`;
}
