import { cn } from "cn";
import { DAY_OPTIONS } from "./post-task-options";

type DaySelectorProps = {
  /** Indexes into DAY_OPTIONS. */
  value: number[];
  onChange: (days: number[]) => void;
};

/** Monday–Sunday toggle chips. */
export function DaySelector({ value, onChange }: DaySelectorProps) {
  const toggle = (index: number) =>
    onChange(
      value.includes(index)
        ? value.filter((day) => day !== index)
        : [...value, index],
    );

  return (
    <div role="group" aria-label="Days" className="flex flex-wrap gap-2">
      {DAY_OPTIONS.map((day, index) => {
        const selected = value.includes(index);
        return (
          <button
            key={day.value}
            type="button"
            aria-pressed={selected}
            onClick={() => toggle(index)}
            className={cn(
              "rounded-lg border px-4 py-2.5 text-sm font-medium transition-colors focus-visible:ring-3 focus-visible:ring-ring/50 focus-visible:outline-none",
              selected
                ? "border-primary bg-primary text-primary-foreground"
                : "border-border bg-card text-foreground hover:bg-accent",
            )}
          >
            {day.label}
          </button>
        );
      })}
    </div>
  );
}
