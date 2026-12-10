const DATE_TIME = new Intl.DateTimeFormat("en-AU", {
  day: "2-digit",
  month: "short",
  year: "numeric",
  hour: "numeric",
  minute: "2-digit",
});

const DATE = new Intl.DateTimeFormat("en-AU", {
  day: "2-digit",
  month: "short",
  year: "numeric",
});

const valid = (value: string | undefined) => {
  const date = value ? new Date(value) : null;
  return date && !Number.isNaN(date.getTime()) ? date : null;
};

/** "05 Dec 2026, 3:40 pm", or `fallback` when missing or invalid. */
export function formatDateTime(value: string | undefined, fallback = "-") {
  const date = valid(value);
  return date ? DATE_TIME.format(date) : fallback;
}

/** "05 Dec 2026", or `fallback` when missing or invalid. */
export function formatDay(value: string | undefined, fallback = "-") {
  const date = valid(value);
  return date ? DATE.format(date) : fallback;
}
