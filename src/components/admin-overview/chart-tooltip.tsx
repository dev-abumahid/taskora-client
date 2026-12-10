import { cn } from "@/lib/utils";
import type { ReactNode } from "react";

type ChartTooltipProps = {
  /** Horizontal position of the hovered column, 0–100 (%). */
  left: number;
  title: string;
  children: ReactNode;
};

/** Small card shown above a hovered chart column. */
export function ChartTooltip({ left, title, children }: ChartTooltipProps) {
  return (
    <div
      role="tooltip"
      className={cn(
        "pointer-events-none absolute top-0 z-10 min-w-32 rounded-lg border bg-popover px-3 py-2 text-xs text-popover-foreground shadow-md",
        left > 50 ? "-translate-x-full" : "",
      )}
      style={{ left: `${left}%` }}
    >
      <p className="mb-1 font-semibold">{title}</p>
      {children}
    </div>
  );
}

type TooltipRowProps = {
  /** Tailwind background class for the series swatch, e.g. "bg-chart-1". */
  swatchClassName: string;
  label: string;
  value: string;
};

export function TooltipRow({ swatchClassName, label, value }: TooltipRowProps) {
  return (
    <p className="flex items-center gap-1.5 text-muted-foreground">
      <span className={cn("size-2 rounded-xs", swatchClassName)} aria-hidden />
      {label}:<span className="font-medium text-foreground">{value}</span>
    </p>
  );
}
