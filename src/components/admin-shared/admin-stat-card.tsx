import { cn } from "@/lib/utils";
import type { LucideIcon } from "lucide-react";

type AdminStatCardProps = {
  label: string;
  value: string;
  /** Small line under the value, e.g. a breakdown. */
  detail?: string;
  icon: LucideIcon;
  /** Tint of the icon tile, e.g. "bg-success/15 text-success". */
  iconClassName: string;
  /** e.g. a tone for a negative figure, or a smaller size for long text. */
  valueClassName?: string;
  /** e.g. a tone for an "All Clear" / "Attention Needed" note. */
  detailClassName?: string;
};

/** Labelled figure with a tinted icon, for admin summary rows. */
export function AdminStatCard({
  label,
  value,
  detail,
  icon: Icon,
  iconClassName,
  valueClassName,
  detailClassName,
}: AdminStatCardProps) {
  return (
    <div className="flex items-start justify-between gap-3 rounded-xl border bg-card p-5 shadow-xs">
      <div className="min-w-0 space-y-1">
        <p className="text-sm font-medium text-muted-foreground">{label}</p>
        <p
          className={cn(
            "truncate text-2xl font-bold text-foreground",
            valueClassName,
          )}
        >
          {value}
        </p>
        {detail && (
          <p
            className={cn(
              "text-xs font-medium text-muted-foreground",
              detailClassName,
            )}
          >
            {detail}
          </p>
        )}
      </div>
      <div className={cn("shrink-0 rounded-lg p-2.5", iconClassName)}>
        <Icon className="size-5" aria-hidden />
      </div>
    </div>
  );
}
