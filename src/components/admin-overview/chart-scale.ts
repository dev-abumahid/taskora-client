const compact = new Intl.NumberFormat("en-AU", {
  notation: "compact",
  maximumFractionDigits: 1,
});

/** 1500 → "1.5K". */
export function formatCompact(value: number) {
  return compact.format(value);
}

/**
 * A rounded axis top and evenly spaced ticks (top first) for values up to
 * `maxValue`, e.g. 37 → max 40, ticks [40, 30, 20, 10, 0].
 */
export function niceScale(maxValue: number, steps = 4) {
  const raw = Math.max(maxValue, 1) / steps;
  const magnitude = 10 ** Math.floor(Math.log10(raw));
  const step =
    [1, 2, 2.5, 5, 10].map((m) => m * magnitude).find((s) => s >= raw) ??
    10 * magnitude;
  const max = step * steps;
  const ticks = Array.from({ length: steps + 1 }, (_, i) => max - i * step);
  return { max, ticks };
}

/** Years selectable on the charts: this year back to 2025. */
export function chartYears() {
  const current = new Date().getFullYear();
  return Array.from(
    { length: Math.max(current - 2025 + 1, 1) },
    (_, i) => current - i,
  );
}
