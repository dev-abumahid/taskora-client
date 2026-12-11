import type { ReactNode } from "react";

type ChartPlotProps = {
  /** Axis values, top first. */
  ticks: number[];
  formatTick: (value: number) => string;
  /** One label per column, e.g. month names. */
  labels: string[];
  /** Plot contents, drawn over the grid in a box the size of the plot area. */
  children: ReactNode;
};

/** Y axis, horizontal grid lines and X labels shared by the admin charts. */
export function ChartPlot({
  ticks,
  formatTick,
  labels,
  children,
}: ChartPlotProps) {
  return (
    <div className="flex gap-2">
      <div
        aria-hidden
        className="flex h-56 shrink-0 flex-col justify-between text-right text-xs text-muted-foreground"
      >
        {ticks.map((tick) => (
          <span key={tick} className="-my-2 leading-4">
            {formatTick(tick)}
          </span>
        ))}
      </div>

      <div className="min-w-0 flex-1">
        <div className="relative h-56">
          <div
            aria-hidden
            className="absolute inset-0 flex flex-col justify-between"
          >
            {ticks.map((tick) => (
              <div key={tick} className="border-t border-border/70" />
            ))}
          </div>
          <div className="absolute inset-0">{children}</div>
        </div>

        <div
          aria-hidden
          className="mt-2 grid text-center text-xs text-muted-foreground"
          style={{
            gridTemplateColumns: `repeat(${labels.length}, minmax(0, 1fr))`,
          }}
        >
          {labels.map((label, index) => (
            <span
              key={`${label}-${index}`}
              // Below sm every other label is invisible (still holding its
              // column, so labels stay under their data); the shown ones may
              // spill, centred, into those empty neighbour columns.
              className={
                index % 2
                  ? "invisible truncate sm:visible"
                  : "flex justify-center whitespace-nowrap sm:block sm:truncate"
              }
            >
              {label}
            </span>
          ))}
        </div>
      </div>
    </div>
  );
}
