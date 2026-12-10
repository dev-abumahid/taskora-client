import { cn } from "@/lib/utils";

const TONES: Record<string, string> = {
  critical:
    "border-destructive bg-destructive/20 text-destructive ring-1 ring-destructive/40",
  high: "border-destructive bg-destructive/10 text-destructive",
  medium: "border-warning bg-warning/10 text-warning",
  low: "border-success bg-success/10 text-success",
};

/** Risk level of a fraud flag, from LOW to CRITICAL. */
export function RiskBadge({ level, label }: { level: string; label?: string }) {
  return (
    <span
      className={cn(
        "inline-flex rounded-md border px-2 py-0.5 text-xs font-bold tracking-wide uppercase",
        TONES[level.toLowerCase()] ??
          "border-muted-foreground bg-muted text-muted-foreground",
      )}
    >
      {label ?? level}
    </span>
  );
}
