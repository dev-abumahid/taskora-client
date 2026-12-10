import { cn } from "@/lib/utils";
import { TrendingDown, TrendingUp } from "lucide-react";

/** "+12.5%" in green with an up arrow, or a red negative change. */
export function ChangeIndicator({ percent }: { percent: number }) {
  const isPositive = percent >= 0;
  const Icon = isPositive ? TrendingUp : TrendingDown;

  return (
    <span
      className={cn(
        "inline-flex items-center gap-1 text-sm font-semibold",
        isPositive ? "text-success" : "text-destructive",
      )}
    >
      <Icon className="size-4" aria-hidden />
      {isPositive ? "+" : ""}
      {percent.toFixed(1)}%
      <span className="sr-only">compared with the previous year</span>
    </span>
  );
}
