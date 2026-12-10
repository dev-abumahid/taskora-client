import type { T_admin_jobs_chart } from "@/types/admin";
import { useState } from "react";
import { ChartHoverColumns } from "./chart-hover-columns";
import { ChartPlot } from "./chart-plot";
import { niceScale } from "./chart-scale";
import { ChartTooltip, TooltipRow } from "./chart-tooltip";

const count = new Intl.NumberFormat("en-AU");

type JobsBarChartProps = {
  months: T_admin_jobs_chart["jobsOverview"];
  year: number;
};

/** Completed and active jobs side by side for each month. */
export function JobsBarChart({ months, year }: JobsBarChartProps) {
  const [active, setActive] = useState<number | null>(null);
  const { max, ticks } = niceScale(
    Math.max(...months.flatMap((m) => [m.completed, m.active])),
  );
  const activeMonth = active === null ? null : months[active];

  return (
    <div className="space-y-3">
      <ChartPlot
        ticks={ticks}
        formatTick={(value) => count.format(value)}
        labels={months.map((m) => m.month)}
      >
        <div
          aria-hidden
          className="grid h-full"
          style={{
            gridTemplateColumns: `repeat(${months.length}, minmax(0, 1fr))`,
          }}
        >
          {months.map((month, index) => (
            <div
              key={`${month.month}-${index}`}
              className="flex h-full items-end justify-center gap-0.5 px-0.5 sm:gap-1"
            >
              <Bar value={month.completed} max={max} className="bg-chart-1" />
              <Bar value={month.active} max={max} className="bg-chart-2" />
            </div>
          ))}
        </div>

        <ChartHoverColumns
          descriptions={months.map(
            (m) =>
              `${m.month} ${year}: ${count.format(m.completed)} completed, ${count.format(m.active)} active`,
          )}
          onActiveChange={setActive}
        />

        {active !== null && activeMonth && (
          <ChartTooltip
            left={((active + 0.5) / months.length) * 100}
            title={`${activeMonth.month}, ${year}`}
          >
            <TooltipRow
              swatchClassName="bg-chart-1"
              label="Completed"
              value={count.format(activeMonth.completed)}
            />
            <TooltipRow
              swatchClassName="bg-chart-2"
              label="Active"
              value={count.format(activeMonth.active)}
            />
          </ChartTooltip>
        )}
      </ChartPlot>

      <div className="flex items-center justify-center gap-4 text-xs text-muted-foreground">
        <LegendItem className="bg-chart-1" label="Completed" />
        <LegendItem className="bg-chart-2" label="Active" />
      </div>
    </div>
  );
}

function Bar({
  value,
  max,
  className,
}: {
  value: number;
  max: number;
  className: string;
}) {
  return (
    <span
      className={`w-full max-w-3 rounded-t-xs ${className}`}
      style={{ height: `${(value / max) * 100}%` }}
    />
  );
}

function LegendItem({
  className,
  label,
}: {
  className: string;
  label: string;
}) {
  return (
    <span className="flex items-center gap-1.5">
      <span className={`size-2.5 rounded-xs ${className}`} aria-hidden />
      {label}
    </span>
  );
}
