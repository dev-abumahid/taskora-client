import { formatMoney, formatSnakeCase } from "@/lib/format";
import { cn } from "@/lib/utils";
import type { T_admin_reward } from "@/types/admin-referral";
import { CircleAlert, Info } from "lucide-react";
import { formatDateTime, formatDay } from "./referral-date";

/** Amount, hold period, thresholds, review dates and the status note. */
export function RewardHero({ reward }: { reward: T_admin_reward }) {
  const money = (amount: number) => formatMoney(amount, reward.currency);
  const negative = reward.status === "reversed" || reward.status === "rejected";
  const facts = [
    ["Threshold Target", money(reward.thresholdAmount)],
    ["Qualifying Volume", money(reward.qualifyingTotalAtCreation)],
    reward.preHoldStatus && [
      "Pre-Hold Status",
      formatSnakeCase(reward.preHoldStatus),
    ],
    reward.activatedAt && [
      "Activated Date",
      formatDateTime(reward.activatedAt),
    ],
    reward.reviewedAt && ["Reviewed Date", formatDateTime(reward.reviewedAt)],
  ].filter((fact): fact is string[] => Boolean(fact));

  return (
    <section className="space-y-4 rounded-xl border bg-primary/5 p-4 sm:p-5">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <p className="text-xs font-medium text-muted-foreground">
            Reward Amount
          </p>
          <p className="text-3xl font-bold text-primary">
            {money(reward.amount)}{" "}
            <span className="text-base font-semibold">{reward.currency}</span>
          </p>
        </div>
        <div className="rounded-lg border bg-card px-3 py-2 text-xs text-muted-foreground">
          <p>Hold Period: {reward.holdingPeriodDays} days</p>
          <p>Available: {formatDay(reward.availableAt, "Immediate")}</p>
        </div>
      </div>

      <dl className="grid grid-cols-2 gap-3 sm:grid-cols-3">
        {facts.map(([label, value]) => (
          <div key={label}>
            <dt className="text-xs text-muted-foreground">{label}</dt>
            <dd className="text-sm font-semibold text-foreground">{value}</dd>
          </div>
        ))}
      </dl>

      {reward.statusReason?.trim() && (
        <p
          className={cn(
            "flex gap-2 rounded-lg border p-3 text-sm",
            negative
              ? "border-destructive/30 bg-destructive/10 text-destructive"
              : "border-primary/20 bg-card text-foreground",
          )}
        >
          {negative ? (
            <CircleAlert className="mt-0.5 size-4 shrink-0" aria-hidden />
          ) : (
            <Info className="mt-0.5 size-4 shrink-0" aria-hidden />
          )}
          Note / Reason: {reward.statusReason}
        </p>
      )}
    </section>
  );
}
