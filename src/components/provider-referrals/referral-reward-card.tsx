import type { T_program_rules, T_wallet_summary } from "@/types/wallet";
import { Users } from "lucide-react";
import { REWARD_PROGRAMS, type T_reward_program } from "./reward-programs";
import { dollars } from "./wallet-format";

type ReferralRewardCardProps = {
  wallet: T_wallet_summary;
  rules: T_program_rules;
  program?: T_reward_program;
};

/** Referral reward per referral, and the wallet's five balances. */
export function ReferralRewardCard({
  wallet,
  rules,
  program = "provider",
}: ReferralRewardCardProps) {
  const config = REWARD_PROGRAMS[program];
  const reward = dollars(
    rules.referralReward || config.fallbackReferralReward,
    0,
  );
  const spent =
    program === "seeker" ? wallet.redeemedTotal : wallet.withdrawnTotal;
  const stats = [
    [
      "Available Balance",
      wallet.availableBalance,
      config.availableSubtitle,
      "text-success",
    ],
    [
      "Pending Balance",
      wallet.pendingBalance,
      "Awaiting clearance",
      "text-warning",
    ],
    ["Reserved Balance", wallet.reservedBalance, "In processing", "text-gold"],
    [config.spentLabel, spent, config.spentSubtitle, "text-sky"],
    [
      "Reversed Total",
      wallet.reversedTotal,
      "Reversed or expired",
      "text-muted-foreground",
    ],
  ] as const;

  return (
    <section className="flex flex-col rounded-xl border bg-card p-4 shadow-xs sm:p-6">
      <div className="flex items-start gap-4">
        <span
          aria-hidden
          className="flex shrink-0 items-center justify-center rounded-lg bg-reward/10 p-3 text-reward"
        >
          <Users className="size-6" />
        </span>
        <div className="min-w-0">
          <h2 className="font-sans text-lg font-bold text-foreground">
            Referral Reward
          </h2>
          <p className="mt-1 text-base font-bold text-reward">
            {reward} per successful referral
          </p>
        </div>
      </div>
      <p className="mt-4 text-xs text-muted-foreground">
        For every provider you refer who completes a qualifying task, you earn{" "}
        {reward}.
      </p>
      <dl className="mt-6 grid grid-cols-2 gap-2 sm:grid-cols-3">
        {stats.map(([title, amount, subtitle, color]) => (
          <div
            key={title}
            className="flex min-w-0 flex-col rounded-lg border bg-card p-4"
          >
            <dt className="truncate text-xs text-muted-foreground">{title}</dt>
            <dd
              className={`mt-0.5 truncate text-lg font-bold tabular-nums ${color}`}
            >
              {dollars(amount)}
            </dd>
            <dd className="truncate text-[10px] text-muted-foreground">
              {subtitle}
            </dd>
          </div>
        ))}
      </dl>
    </section>
  );
}
