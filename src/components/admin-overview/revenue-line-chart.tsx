import { formatCurrency } from "@/lib/format";
import type { T_admin_revenue_chart } from "@/types/admin";
import { useId, useState } from "react";
import { ChartHoverColumns } from "./chart-hover-columns";
import { ChartPlot } from "./chart-plot";
import { formatCompact, niceScale } from "./chart-scale";
import { ChartTooltip, TooltipRow } from "./chart-tooltip";

type RevenueLineChartProps = {
  points: T_admin_revenue_chart["monthlyRevenue"];
  year: number;
  currency?: string;
};

/** Smooth area line of monthly revenue. */
export function RevenueLineChart({
  points,
  year,
  currency = "AUD",
}: RevenueLineChartProps) {
  const [active, setActive] = useState<number | null>(null);
  const gradientId = useId();
  const { max, ticks } = niceScale(Math.max(...points.map((p) => p.value)));

  // Plot space is 0–100 on both axes; each point sits mid-column.
  const coords = points.map((point, index) => ({
    x: ((index + 0.5) / points.length) * 100,
    y: 100 - (point.value / max) * 100,
  }));
  const line = smoothPath(coords);
  const first = coords[0];
  const last = coords[coords.length - 1];
  const area = `${line} L${last.x},100 L${first.x},100 Z`;
  const activePoint = active === null ? null : points[active];

  return (
    <ChartPlot
      ticks={ticks}
      formatTick={(value) => `$${formatCompact(value)}`}
      labels={points.map((p) => p.month)}
    >
      <svg
        aria-hidden
        viewBox="0 0 100 100"
        preserveAspectRatio="none"
        className="size-full overflow-visible text-chart-3"
      >
        <defs>
          <linearGradient id={gradientId} x1="0" x2="0" y1="0" y2="1">
            <stop offset="0%" stopColor="currentColor" stopOpacity={0.25} />
            <stop offset="100%" stopColor="currentColor" stopOpacity={0} />
          </linearGradient>
        </defs>
        <path d={area} fill={`url(#${gradientId})`} />
        <path
          d={line}
          fill="none"
          stroke="currentColor"
          strokeWidth={3}
          strokeLinecap="round"
          vectorEffect="non-scaling-stroke"
        />
      </svg>

      {active !== null && (
        <span
          aria-hidden
          className="pointer-events-none absolute size-3 -translate-1/2 rounded-full border-2 border-background bg-chart-3"
          style={{ left: `${coords[active].x}%`, top: `${coords[active].y}%` }}
        />
      )}

      <ChartHoverColumns
        descriptions={points.map(
          (p) => `${p.month} ${year}: ${formatCurrency(p.value, currency)}`,
        )}
        onActiveChange={setActive}
      />

      {active !== null && activePoint && (
        <ChartTooltip
          left={coords[active].x}
          title={`${activePoint.month}, ${year}`}
        >
          <TooltipRow
            swatchClassName="bg-chart-3"
            label="Revenue"
            value={formatCurrency(activePoint.value, currency)}
          />
        </ChartTooltip>
      )}
    </ChartPlot>
  );
}

type Point = { x: number; y: number };

/** Catmull-Rom curve through the points, as an SVG path. */
function smoothPath(points: Point[]) {
  if (points.length === 0) return "";
  let d = `M${points[0].x},${points[0].y}`;
  for (let i = 0; i < points.length - 1; i++) {
    const p0 = points[i - 1] ?? points[i];
    const p1 = points[i];
    const p2 = points[i + 1];
    const p3 = points[i + 2] ?? p2;
    const c1 = { x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6 };
    const c2 = { x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6 };
    // Keep the curve from dipping below zero or above the top.
    const clamp = (v: number) => Math.min(Math.max(v, 0), 100);
    d += ` C${c1.x},${clamp(c1.y)} ${c2.x},${clamp(c2.y)} ${p2.x},${p2.y}`;
  }
  return d;
}
