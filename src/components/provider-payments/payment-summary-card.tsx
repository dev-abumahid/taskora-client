import { Skeleton } from "@/components/ui/skeleton";
import { formatCurrency } from "@/lib/format";
import { cn } from "cn";
import type { LucideIcon } from "lucide-react";

type PaymentSummaryCardProps = {
  label: string;
  amount?: number;
  currency?: string;
  isLoading: boolean;
  icon: LucideIcon;
  /** Icon colours, e.g. "bg-success/10 text-success". */
  iconClassName: string;
};

export function PaymentSummaryCard({
  label,
  amount,
  currency,
  isLoading,
  icon: Icon,
  iconClassName,
}: PaymentSummaryCardProps) {
  return (
    <div className="flex items-center gap-4 rounded-xl border bg-card p-5">
      <div className="flex min-w-0 flex-1 flex-col gap-1">
        <p className="text-sm text-muted-foreground">{label}</p>
        {isLoading ? (
          <Skeleton className="h-8 w-28" />
        ) : (
          <p className="text-2xl font-bold text-foreground tabular-nums">
            {amount === undefined ? "-" : formatCurrency(amount, currency)}
          </p>
        )}
      </div>
      <span
        aria-hidden
        className={cn(
          "flex size-11 shrink-0 items-center justify-center rounded-full",
          iconClassName,
        )}
      >
        <Icon className="size-5" />
      </span>
    </div>
  );
}
