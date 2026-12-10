import type { T_referred_user } from "@/types/wallet";
import { cn } from "cn";
import { TonePill } from "./tone-pill";
import {
  TONES,
  formatDayMonthYear,
  referredName,
  referredStatus,
  signedDollars,
} from "./wallet-format";

/** A referred provider: initial, name, role, masked email, joined date. */
export function ReferredUserItem({ user }: { user: T_referred_user }) {
  const status = referredStatus(user);
  const name = referredName(user);
  const qualified = user.status.toLowerCase() === "qualified";

  return (
    <li className="flex items-center gap-3 px-4 py-3.5">
      <span
        aria-hidden
        className={cn(
          "flex size-10 shrink-0 items-center justify-center rounded-full text-sm font-bold",
          TONES[
            qualified
              ? "success"
              : /rejected|fraud_flagged/.test(user.status)
                ? "danger"
                : "muted"
          ],
        )}
      >
        {name[0]?.toUpperCase() ?? "?"}
      </span>
      <div className="flex min-w-0 flex-1 flex-col gap-0.5">
        <p className="flex min-w-0 items-center gap-2">
          <span className="truncate text-sm font-semibold text-foreground">
            {name}
          </span>
          {user.referredRole && (
            <span className="shrink-0 rounded bg-muted px-1.5 py-0.5 text-[10px] font-semibold text-muted-foreground uppercase">
              {user.referredRole}
            </span>
          )}
        </p>
        {user.maskedEmail && user.maskedEmail !== name && (
          <p className="truncate text-xs text-muted-foreground">
            {user.maskedEmail}
          </p>
        )}
        <p className="text-xs text-muted-foreground">
          Joined {formatDayMonthYear(user.registeredAt, "recently")}
        </p>
      </div>
      <div className="flex shrink-0 flex-col items-end gap-1.5">
        <TonePill tone={status.tone} label={status.label} />
        {qualified && user.rewardEarned > 0 && (
          <p className="text-sm font-bold text-success tabular-nums">
            {signedDollars(user.rewardEarned, "+")}
          </p>
        )}
      </div>
    </li>
  );
}
