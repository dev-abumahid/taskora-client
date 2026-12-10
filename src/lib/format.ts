const relativeTime = new Intl.RelativeTimeFormat("en", { numeric: "auto" });

const UNITS: [Intl.RelativeTimeFormatUnit, number][] = [
  ["year", 60 * 60 * 24 * 365],
  ["month", 60 * 60 * 24 * 30],
  ["day", 60 * 60 * 24],
  ["hour", 60 * 60],
  ["minute", 60],
];

/** "3 hours ago", "yesterday", "just now". */
export function formatTimeAgo(value: string | Date | null | undefined) {
  if (!value) return "recently";
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return "recently";

  const seconds = Math.round((date.getTime() - Date.now()) / 1000);
  for (const [unit, unitSeconds] of UNITS) {
    if (Math.abs(seconds) >= unitSeconds) {
      return relativeTime.format(Math.round(seconds / unitSeconds), unit);
    }
  }
  return "just now";
}

/** Whole-dollar currency, e.g. "$120". Falls back to AUD for unknown codes. */
export function formatCurrency(amount: number, currency = "AUD") {
  const options: Intl.NumberFormatOptions = {
    style: "currency",
    maximumFractionDigits: 0,
  };
  try {
    return new Intl.NumberFormat("en-AU", { ...options, currency }).format(
      amount,
    );
  } catch {
    return new Intl.NumberFormat("en-AU", {
      ...options,
      currency: "AUD",
    }).format(amount);
  }
}

/** "Dec 8, 2026". */
export function formatDate(value: string | Date) {
  return new Intl.DateTimeFormat("en-AU", {
    month: "short",
    day: "numeric",
    year: "numeric",
  }).format(new Date(value));
}

/** "single_task" → "Single Task". */
export function formatSnakeCase(value: string | null | undefined) {
  return (value ?? "")
    .split("_")
    .filter(Boolean)
    .map((word) => word[0].toUpperCase() + word.slice(1).toLowerCase())
    .join(" ");
}

/** Currency with cents, e.g. "$12.50". */
export function formatMoney(amount: number, currency = "AUD") {
  try {
    return new Intl.NumberFormat("en-AU", {
      style: "currency",
      currency,
    }).format(amount);
  } catch {
    return new Intl.NumberFormat("en-AU", {
      style: "currency",
      currency: "AUD",
    }).format(amount);
  }
}
