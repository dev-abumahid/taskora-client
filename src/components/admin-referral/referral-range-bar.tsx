import { DateRangeFilter } from "@/components/provider-referrals/date-range-filter";
import type { T_date_range } from "@/components/provider-referrals/date-range";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { RefreshCw } from "lucide-react";
import { lastDays } from "./use-referral-range";

const PRESETS = [
  { label: "Last 7 Days", days: 7 },
  { label: "Last 30 Days", days: 30 },
];

type ReferralRangeBarProps = {
  range: T_date_range;
  onChange: (range: T_date_range | null) => void;
  onRefresh: () => void;
  isRefreshing: boolean;
};

const sameRange = (a: T_date_range, b: T_date_range) =>
  a.from === b.from && a.to === b.to;

/** 7 / 30 day presets, a custom range and refresh. */
export function ReferralRangeBar({
  range,
  onChange,
  onRefresh,
  isRefreshing,
}: ReferralRangeBarProps) {
  return (
    <div className="flex flex-wrap items-center gap-2 rounded-xl border bg-card p-3 shadow-xs">
      {PRESETS.map(({ label, days }) => {
        const preset = lastDays(days);
        const active = sameRange(range, preset);
        return (
          <Button
            key={days}
            type="button"
            variant={active ? "default" : "outline"}
            size="sm"
            className="rounded-full"
            aria-pressed={active}
            onClick={() => onChange(preset)}
          >
            {label}
          </Button>
        );
      })}
      <DateRangeFilter value={range} onChange={onChange} />
      <Button
        type="button"
        variant="ghost"
        size="icon-sm"
        className="ml-auto"
        aria-label="Refresh analytics"
        title="Refresh analytics"
        disabled={isRefreshing}
        onClick={onRefresh}
      >
        <RefreshCw className={cn(isRefreshing && "animate-spin")} />
      </Button>
    </div>
  );
}
