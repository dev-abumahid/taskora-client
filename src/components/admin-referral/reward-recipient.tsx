import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import type { T_reward_user } from "@/types/admin-referral";
import { UserRound } from "lucide-react";
import { RewardDetailSection } from "./reward-detail-section";

/** Email, role, referral code and account state of the reward owner. */
export function RewardRecipient({ user }: { user: T_reward_user }) {
  const fields = [
    ["Email Address", user.email || "-"],
    ["Role", user.role.toUpperCase() || "-"],
    ["Referral Code", user.referralCode ?? "N/A"],
  ];
  return (
    <RewardDetailSection
      title="Reward Recipient Profile"
      icon={UserRound}
      aside={
        <UserStatusBadge status={user.isSuspended ? "suspended" : "active"} />
      }
    >
      <dl className="grid gap-3 sm:grid-cols-3">
        {fields.map(([label, value]) => (
          <div key={label} className="min-w-0">
            <dt className="text-xs text-muted-foreground">{label}</dt>
            <dd className="truncate text-sm font-medium text-foreground select-all">
              {value}
            </dd>
          </div>
        ))}
      </dl>
    </RewardDetailSection>
  );
}
