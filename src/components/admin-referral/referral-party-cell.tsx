import type { T_referral_party } from "@/types/admin-referral";
import { RolePill } from "./role-pill";

type ReferralPartyCellProps = {
  party?: T_referral_party;
  /** Role from the referral row when the user record has none. */
  role?: string;
  fallback: string;
};

/** Name (or email), role and email of one side of a referral. */
export function ReferralPartyCell({
  party,
  role,
  fallback,
}: ReferralPartyCellProps) {
  if (!party) return <span className="text-muted-foreground">{fallback}</span>;
  return (
    <div className="min-w-0 space-y-1">
      <p className="truncate font-semibold text-foreground">
        {party.name ?? party.email}
      </p>
      <div className="flex items-center gap-1.5">
        <RolePill role={role ?? party.role} />
        {party.name && (
          <span className="truncate text-xs text-muted-foreground">
            {party.email}
          </span>
        )}
      </div>
    </div>
  );
}
