import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { cn } from "@/lib/utils";
import type { T_reward_fraud_flag } from "@/types/admin-referral";
import {
  CircleCheck,
  ShieldAlert,
  ShieldCheck,
  TriangleAlert,
} from "lucide-react";
import { RewardDetailSection } from "./reward-detail-section";

/** Fraud rules this reward tripped, or a clean bill of health. */
export function RewardFraudFlags({ flags }: { flags: T_reward_fraud_flag[] }) {
  return (
    <RewardDetailSection
      title={
        flags.length
          ? `Anti-Fraud & Security Checks (${flags.length})`
          : "Anti-Fraud Verification"
      }
      icon={flags.length ? ShieldAlert : ShieldCheck}
    >
      {flags.length === 0 ? (
        <p className="flex items-center gap-2 rounded-lg border border-success/30 bg-success/10 p-3 text-sm text-success">
          <CircleCheck className="size-4 shrink-0" aria-hidden />
          No security risks or fraud flags detected for this reward.
        </p>
      ) : (
        <ul className="space-y-2">
          {flags.map((flag) => {
            const cleared = flag.status.toLowerCase() === "cleared";
            return (
              <li
                key={flag.id}
                className={cn(
                  "flex gap-2 rounded-lg border p-3",
                  cleared
                    ? "border-border bg-muted/50"
                    : "border-destructive/30 bg-destructive/5",
                )}
              >
                <TriangleAlert
                  className={cn(
                    "mt-0.5 size-4 shrink-0",
                    cleared ? "text-muted-foreground" : "text-destructive",
                  )}
                  aria-hidden
                />
                <div className="min-w-0 flex-1 space-y-1">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <p className="text-xs font-bold tracking-wide text-foreground uppercase">
                      Rule: {flag.rule.replaceAll("_", " ")}
                    </p>
                    <UserStatusBadge status={flag.status} />
                  </div>
                  {flag.details.length > 0 && (
                    <p className="text-xs break-words text-muted-foreground">
                      Matched Details: {flag.details.join(", ")}
                    </p>
                  )}
                </div>
              </li>
            );
          })}
        </ul>
      )}
    </RewardDetailSection>
  );
}
