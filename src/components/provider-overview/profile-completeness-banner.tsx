import type { T_provider_completeness } from "@/types/provider-settings";
import { ArrowRight, CheckCircle2, CircleAlert } from "lucide-react";
import { Link } from "react-router";

type ChecklistItem = {
  label: string;
  done: boolean;
  to: string;
};

/** Banner guiding the provider to finish remaining onboarding/verification steps. */
export function ProfileCompletenessBanner({
  completeness,
}: {
  completeness?: T_provider_completeness;
}) {
  if (!completeness) return null;

  const items: ChecklistItem[] = [
    {
      label: "Profile Info",
      done: completeness.profile === "completed",
      to: "/dashboard/provider/setting",
    },
    {
      label: "Verification",
      done: completeness.verification === "completed",
      to: "/dashboard/provider/setting?tab=verification",
    },
    {
      label: "Bank Account",
      done: completeness.bankDetail === "completed",
      to: "/dashboard/provider/setting?tab=bank-account",
    },
    {
      label: "Stripe Payouts",
      done: completeness.stripeAccount === "completed",
      to: "/dashboard/provider/setting?tab=bank-account",
    },
  ];

  const completedCount = items.filter((item) => item.done).length;
  if (completedCount === items.length) return null;

  const percent = Math.round((completedCount / items.length) * 100);

  return (
    <div className="flex flex-col gap-3 rounded-xl border border-primary/30 bg-accent/40 p-5">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="flex items-center gap-2">
          <CircleAlert className="size-5 text-primary" aria-hidden />
          <div>
            <h2 className="text-sm font-semibold text-foreground">
              Complete your provider setup ({completedCount} of {items.length})
            </h2>
            <p className="text-xs text-muted-foreground">
              Finish these steps to unlock full bidding, messaging, and payouts.
            </p>
          </div>
        </div>
        <span className="text-xs font-bold text-primary">{percent}%</span>
      </div>

      <div className="h-2 w-full overflow-hidden rounded-full bg-muted">
        <div
          className="h-full rounded-full bg-primary transition-all"
          style={{ width: `${percent}%` }}
        />
      </div>

      <div className="flex flex-wrap gap-2">
        {items.map((item) => (
          <Link
            key={item.label}
            to={item.to}
            className={
              item.done
                ? "inline-flex items-center gap-1.5 rounded-full border border-success/40 bg-success/10 px-3 py-1 text-xs font-medium text-success"
                : "inline-flex items-center gap-1.5 rounded-full border bg-card px-3 py-1 text-xs font-medium text-foreground hover:border-primary hover:text-primary"
            }
          >
            {item.done ? (
              <CheckCircle2 className="size-3.5" aria-hidden />
            ) : (
              <ArrowRight className="size-3.5" aria-hidden />
            )}
            <span>{item.label}</span>
          </Link>
        ))}
      </div>
    </div>
  );
}
