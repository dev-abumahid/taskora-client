import { cn } from "@/lib/utils";
import { AUDIENCE_OPTIONS, type Audience } from "./how-it-works-data";

type AudienceToggleProps = {
  value: Audience;
  onChange: (audience: Audience) => void;
  /** id of the panel these tabs control. */
  controls: string;
};

/** Seeker / provider switch, built as an accessible tab list. */
export function AudienceToggle({
  value,
  onChange,
  controls,
}: AudienceToggleProps) {
  const selectAdjacent = (direction: 1 | -1) => {
    const index = AUDIENCE_OPTIONS.findIndex(
      (option) => option.value === value,
    );
    const next =
      AUDIENCE_OPTIONS[
        (index + direction + AUDIENCE_OPTIONS.length) % AUDIENCE_OPTIONS.length
      ];
    onChange(next.value);
    document.getElementById(`audience-tab-${next.value}`)?.focus();
  };

  return (
    <div
      role="tablist"
      aria-label="Choose your journey"
      className="mx-auto grid w-full max-w-115 grid-cols-2 gap-1 rounded-[1.25rem] bg-accent p-2"
      onKeyDown={(event) => {
        if (event.key === "ArrowRight") selectAdjacent(1);
        if (event.key === "ArrowLeft") selectAdjacent(-1);
      }}
    >
      {AUDIENCE_OPTIONS.map(({ value: option, eyebrow, label, icon: Icon }) => {
        const selected = option === value;
        return (
          <button
            key={option}
            id={`audience-tab-${option}`}
            type="button"
            role="tab"
            aria-selected={selected}
            aria-controls={controls}
            tabIndex={selected ? 0 : -1}
            onClick={() => onChange(option)}
            className={cn(
              "flex items-center gap-2 rounded-2xl px-2.5 py-3 text-left transition-all focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none sm:px-3.5",
              selected
                ? "bg-card shadow-md shadow-primary/10"
                : "hover:bg-card/50",
            )}
          >
            <span
              className={cn(
                "flex size-8 shrink-0 items-center justify-center rounded-[0.625rem] transition-colors",
                selected
                  ? "bg-primary/10 text-primary"
                  : "bg-muted-foreground/10 text-muted-foreground",
              )}
            >
              <Icon className="size-4" aria-hidden />
            </span>
            <span className="flex min-w-0 flex-col">
              <span
                className={cn(
                  "text-[0.6rem] font-bold tracking-wider uppercase",
                  selected ? "text-foreground" : "text-muted-foreground",
                )}
              >
                {eyebrow}
              </span>
              <span
                className={cn(
                  "text-xs font-bold sm:text-[0.8rem]",
                  selected ? "text-foreground" : "text-muted-foreground",
                )}
              >
                {label}
              </span>
            </span>
          </button>
        );
      })}
    </div>
  );
}
