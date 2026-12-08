import { cn } from "@/lib/utils";
import { BriefcaseBusiness, ChevronRight } from "lucide-react";

type FloatingCardProps = {
  className?: string;
};

const floatingCardClass = "rounded-xl bg-card text-foreground shadow-xl";

/** Decorative "New Job Request" notification card. */
export function JobRequestCard({ className }: FloatingCardProps) {
  return (
    <div
      className={cn(
        floatingCardClass,
        "flex items-center gap-3 p-3.5",
        className,
      )}
    >
      <span className="flex size-9.5 shrink-0 items-center justify-center rounded-full bg-primary text-primary-foreground">
        <BriefcaseBusiness className="size-5" aria-hidden />
      </span>
      <span className="flex flex-col">
        <span className="text-base font-bold">New Job Request</span>
        <span className="text-xs font-bold text-muted-foreground">
          Furniture Assembly
        </span>
      </span>
      <ChevronRight className="size-5" aria-hidden />
    </div>
  );
}

/** Decorative "Total Earnings" stat card. */
export function EarningsCard({ className }: FloatingCardProps) {
  return (
    <div
      className={cn(floatingCardClass, "flex flex-col px-6 py-4", className)}
    >
      <span className="text-sm">Total Earnings</span>
      <span className="text-2xl font-bold">$1,240</span>
      <span className="text-xs font-semibold text-success">
        ↑ 20% this month
      </span>
    </div>
  );
}
