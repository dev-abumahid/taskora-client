import { cn } from "@/lib/utils";
import type { LucideIcon } from "lucide-react";

type HeroFloatingBadgeProps = {
  icon: LucideIcon;
  text: string;
  /** `success` tints the icon green (used for "You've been paid!"). */
  tone?: "primary" | "success";
  className?: string;
};

/** Small tilted notification pill floating around the hero image. */
export function HeroFloatingBadge({
  icon: Icon,
  text,
  tone = "primary",
  className,
}: HeroFloatingBadgeProps) {
  return (
    <div
      className={cn(
        "absolute flex items-center gap-2 rounded-xl bg-card/95 py-1.5 pr-3 pl-2 shadow-xl shadow-primary/15 lg:gap-2.5 lg:rounded-2xl lg:py-2.5 lg:pr-4 lg:pl-2.5",
        className,
      )}
    >
      <span
        className={cn(
          "flex size-6 shrink-0 items-center justify-center rounded-full lg:size-8",
          tone === "success"
            ? "bg-success/15 text-success"
            : "bg-accent text-primary",
        )}
      >
        <Icon className="size-3 lg:size-4" aria-hidden />
      </span>
      <span className="text-xs font-bold whitespace-nowrap text-foreground lg:text-sm">
        {text}
      </span>
    </div>
  );
}
