import { cn } from "@/lib/utils";
import type { T_referral_overview } from "@/types/admin-referral";
import { Filter } from "lucide-react";
import { ReferralSectionCard } from "./referral-section-card";

type FunnelRow = {
  label: string;
  count: number;
  barClassName: string;
  highlighted?: boolean;
};

/** Invites → registered → qualified, plus rejected and fraud-flagged. */
export function ReferralFunnelCard({
  referrals,
}: {
  referrals: T_referral_overview["referrals"];
}) {
  const base = referrals.total > 0 ? referrals.total : 1;
  const rows: FunnelRow[] = [
    {
      label: "Total Referral Invites",
      count: referrals.total,
      barClassName: "bg-muted-foreground/60",
    },
    {
      label: "Account Registered",
      count: referrals.registered,
      barClassName: "bg-primary",
    },
    {
      label: "Milestone Qualified (Reward Earned)",
      count: referrals.qualified,
      barClassName: "bg-success",
      highlighted: true,
    },
    {
      label: "Ineligible / Rejected",
      count: referrals.rejected,
      barClassName: "bg-warning",
    },
    {
      label: "Fraud Flagged",
      count: referrals.fraudFlagged,
      barClassName: "bg-destructive",
    },
  ];

  return (
    <ReferralSectionCard
      title="Referral Conversion Funnel"
      description="Progression from referral invite to qualified milestone"
      icon={Filter}
    >
      <ul className="space-y-4">
        {rows.map((row, index) => {
          const share = index === 0 ? 1 : row.count / base;
          const percent = `${(share * 100).toFixed(1)}%`;
          return (
            <li key={row.label} className="space-y-1.5">
              <div className="flex items-center justify-between gap-3 text-sm">
                <span
                  className={cn(
                    "text-muted-foreground",
                    row.highlighted && "font-semibold text-foreground",
                  )}
                >
                  {row.label}
                </span>
                <span className="flex shrink-0 items-center gap-2">
                  <span className="font-semibold text-foreground">
                    {row.count}
                  </span>
                  <span className="rounded bg-muted px-1.5 py-0.5 text-xs font-medium text-muted-foreground">
                    {percent}
                  </span>
                </span>
              </div>
              <div
                role="progressbar"
                aria-label={row.label}
                aria-valuenow={Math.round(share * 100)}
                aria-valuemin={0}
                aria-valuemax={100}
                className="h-1.5 overflow-hidden rounded-full bg-muted"
              >
                <div
                  className={cn("h-full rounded-full", row.barClassName)}
                  style={{ width: `${Math.min(share, 1) * 100}%` }}
                />
              </div>
            </li>
          );
        })}
      </ul>
    </ReferralSectionCard>
  );
}
