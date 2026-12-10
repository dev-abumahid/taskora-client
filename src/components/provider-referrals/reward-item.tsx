import type { T_wallet_reward } from "@/types/wallet";
import { cn } from "cn";
import { Gift, Info, Users } from "lucide-react";
import { TonePill } from "./tone-pill";
import {
  TONES,
  cleanDescription,
  formatDayMonthYear,
  isRegistrationReward,
  rewardStatus,
  rewardTitle,
  signedDollars,
  type T_tone,
} from "./wallet-format";

/** One reward: type, description, hold reason, date, amount and status. */
export function RewardItem({ reward }: { reward: T_wallet_reward }) {
  const status = rewardStatus(reward);
  const description = cleanDescription(reward.description, reward.relatedIds);
  const reason = reward.statusReason.replaceAll("_", " ").trim();
  const Icon = isRegistrationReward(reward) ? Gift : Users;
  // Flutter: purple when withdrawable, orange on hold, amber otherwise.
  const rawStatus = reward.status.toLowerCase();
  const iconTone: T_tone =
    rawStatus === "available"
      ? "reward"
      : rawStatus === "on_hold"
        ? "orange"
        : "warning";

  return (
    <li className="flex items-start gap-3 px-4 py-3.5">
      <span
        aria-hidden
        className={cn(
          "flex size-10 shrink-0 items-center justify-center rounded-full",
          TONES[iconTone],
        )}
      >
        <Icon className="size-5" />
      </span>
      <div className="flex min-w-0 flex-1 flex-col gap-1">
        <p className="truncate text-sm font-semibold text-foreground">
          {rewardTitle(reward)}
        </p>
        {description && (
          <p className="line-clamp-2 text-xs text-muted-foreground">
            {description}
          </p>
        )}
        {reason && (
          <p
            className={cn(
              "flex w-fit items-start gap-1 rounded-md px-2 py-0.5 text-xs capitalize",
              TONES.orange,
            )}
          >
            <Info className="mt-0.5 size-3 shrink-0" aria-hidden />
            {reason}
          </p>
        )}
        <p className="text-xs text-muted-foreground">
          {formatDayMonthYear(reward.createdAt)}
        </p>
      </div>
      <div className="flex shrink-0 flex-col items-end gap-1.5">
        <p className="text-sm font-bold text-success tabular-nums">
          {signedDollars(reward.amount, "+")}
        </p>
        <TonePill tone={status.tone} label={status.label} />
      </div>
    </li>
  );
}
