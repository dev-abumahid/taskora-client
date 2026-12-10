import { CopyIdButton } from "@/components/admin-shared/copy-id-button";
import type { T_reward_user } from "@/types/admin-referral";
import { RolePill } from "./role-pill";

type FlagAccountCardProps = {
  title: string;
  user?: T_reward_user;
};

/** One of the two colliding accounts in the fraud flag details. */
export function FlagAccountCard({ title, user }: FlagAccountCardProps) {
  return (
    <section className="min-w-0 space-y-2 rounded-xl border p-4">
      <div className="flex items-center justify-between gap-2">
        <h4 className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
          {title}
        </h4>
        {user && <RolePill role={user.role} />}
      </div>
      <p className="truncate font-semibold text-foreground">
        {user?.email || "Unknown User"}
      </p>
      {user && (
        <ul className="space-y-1 text-xs text-muted-foreground">
          {user.referralCode && (
            <li>
              Ref Code:{" "}
              <span className="font-mono font-semibold text-foreground">
                {user.referralCode}
              </span>
            </li>
          )}
          <li className="flex items-center gap-1">
            User ID:
            <span className="truncate font-mono" title={user.id}>
              {user.id}
            </span>
            <CopyIdButton id={user.id} label="Copy user ID" />
          </li>
        </ul>
      )}
    </section>
  );
}
