import { formatMoney } from "@/lib/format";
import { cn } from "@/lib/utils";
import type {
  T_amount_count,
  T_referral_overview,
} from "@/types/admin-referral";
import { Landmark } from "lucide-react";
import { ReferralSectionCard } from "./referral-section-card";

type StatusTile = {
  title: string;
  badge: string;
  description: string;
  value: T_amount_count;
  /** Dot, badge and border tone. */
  tone: string;
};

/** Available, on-hold and reversed rewards with their totals. */
export function RewardsByStatusCard({
  rewards,
  currency,
}: {
  rewards: T_referral_overview["rewardsByStatus"];
  currency: string;
}) {
  const tiles: StatusTile[] = [
    {
      title: "Available for Payout / Use",
      badge: "Available",
      description:
        "Matured rewards ready for provider withdrawal or seeker checkout",
      value: rewards.available,
      tone: "text-success bg-success/10 border-success/30",
    },
    {
      title: "On-Hold (Fraud Lock Period)",
      badge: "On Hold",
      description:
        "Subject to verification holding days before moving to Available",
      value: rewards.onHold,
      tone: "text-warning bg-warning/10 border-warning/30",
    },
    {
      title: "Reversed / Revoked",
      badge: "Reversed",
      description: "Clawed back due to task dispute, cancellation, or fraud",
      value: rewards.reversed,
      tone: "text-destructive bg-destructive/10 border-destructive/30",
    },
  ];

  return (
    <ReferralSectionCard
      title="Rewards By Status"
      description="Outstanding reward obligations by lifecycle state"
      icon={Landmark}
    >
      <ul className="space-y-3">
        {tiles.map((tile) => (
          <li key={tile.badge} className="space-y-2 rounded-lg border p-3.5">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <span className="flex items-center gap-2 text-sm font-semibold text-foreground">
                <span
                  className={cn("size-2 rounded-full bg-current", tile.tone)}
                  aria-hidden
                />
                {tile.title}
              </span>
              <span
                className={cn(
                  "rounded-md border px-2 py-0.5 text-[0.65rem] font-bold tracking-wide uppercase",
                  tile.tone,
                )}
              >
                {tile.badge}
              </span>
            </div>
            <div className="flex items-baseline justify-between gap-2">
              <span className="text-sm text-muted-foreground">
                {tile.value.count} reward{tile.value.count === 1 ? "" : "s"}
              </span>
              <span className="text-lg font-bold text-foreground">
                {formatMoney(tile.value.amount, currency)}
              </span>
            </div>
            <p className="text-xs text-muted-foreground">{tile.description}</p>
          </li>
        ))}
      </ul>
    </ReferralSectionCard>
  );
}
