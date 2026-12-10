import type { T_program_rules, T_referral_progress } from "@/types/wallet";
import { cn } from "cn";
import { Gift } from "lucide-react";
import { REWARD_PROGRAMS, type T_reward_program } from "./reward-programs";
import { dollars } from "./wallet-format";

type RegistrationRewardCardProps = {
  progress: T_referral_progress;
  rules: T_program_rules;
  program?: T_reward_program;
};

/** Share of the qualifying task amount done so far, 0–1. */
function progressRatio({ minimum, remaining }: T_referral_progress) {
  if (minimum <= 0) return 1;
  const done = Math.min(Math.max(minimum - remaining, 0), minimum);
  return done / minimum;
}

/** Progress towards the one-off registration reward. */
export function RegistrationRewardCard({
  progress,
  rules,
  program = "provider",
}: RegistrationRewardCardProps) {
  const config = REWARD_PROGRAMS[program];
  const ratio = progressRatio(progress);
  const completed = progress.qualified || ratio >= 1;
  const percent = completed ? 100 : Math.round(ratio * 100);
  const reward = dollars(
    rules.registrationReward || config.fallbackRegistrationReward,
    0,
  );
  const threshold = dollars(
    progress.minimum ||
      rules.minimumTaskAmount ||
      config.fallbackThreshold,
    0,
  );

  return (
    <section className="flex flex-col gap-4 rounded-xl border bg-card p-4 shadow-xs sm:p-6">
      <div className="flex items-start gap-4">
        <span
          aria-hidden
          className="flex shrink-0 items-center justify-center rounded-lg bg-reward/10 p-3 text-reward"
        >
          <Gift className="size-6" />
        </span>
        <div className="min-w-0 flex-1">
          <h2 className="font-sans text-lg font-bold text-foreground">
            Registration Reward
          </h2>
          <p className="mt-1 text-2xl font-bold text-reward tabular-nums">
            {reward}
          </p>
        </div>
        <span
          className={cn(
            "shrink-0 rounded-full px-3 py-1 text-[10px] font-semibold",
            completed
              ? "bg-success/10 text-success"
              : "bg-warning/10 text-warning",
          )}
        >
          {completed ? "Completed" : `${percent}% complete`}
        </span>
      </div>
      <p className="text-xs text-muted-foreground">
        {completed
          ? config.registrationDoneText(threshold, reward)
          : config.registrationText(threshold, reward)}
      </p>
      <div
        role="progressbar"
        aria-label="Registration reward progress"
        aria-valuemin={0}
        aria-valuemax={100}
        aria-valuenow={percent}
        className="h-2 overflow-hidden rounded-full bg-border"
      >
        <div
          className={cn(
            "h-full rounded-full transition-[width]",
            completed ? "bg-success" : "bg-primary",
          )}
          style={{ width: `${percent}%` }}
        />
      </div>
    </section>
  );
}
