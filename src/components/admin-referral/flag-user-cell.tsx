import type { T_reward_user } from "@/types/admin-referral";
import { RolePill } from "./role-pill";

type FlagUserCellProps = {
  user?: T_reward_user;
  fallback: string;
};

/** Email, role and referral code of an account in a fraud flag. */
export function FlagUserCell({ user, fallback }: FlagUserCellProps) {
  if (!user) return <span className="text-muted-foreground">{fallback}</span>;
  return (
    <div className="min-w-0 space-y-1">
      <p className="truncate font-semibold text-foreground">
        {user.email || fallback}
      </p>
      <div className="flex items-center gap-1.5">
        <RolePill role={user.role} />
        {user.referralCode && (
          <span className="font-mono text-xs text-muted-foreground">
            {user.referralCode}
          </span>
        )}
      </div>
    </div>
  );
}
