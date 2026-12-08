import {
  Ban,
  BriefcaseBusiness,
  CircleCheck,
  Info,
  Infinity as InfinityIcon,
  ShieldCheck,
  Users,
  type LucideIcon,
} from "lucide-react";
import { MIN_TASK_VALUE, type ReferralTerms } from "./referral-terms";

function SummaryRow({
  icon: Icon,
  title,
  lines,
}: {
  icon: LucideIcon;
  title: string;
  lines: string[];
}) {
  return (
    <li className="flex items-start gap-3.5 rounded-2xl border bg-card px-4.5 py-4">
      <span className="flex size-11.5 shrink-0 items-center justify-center rounded-[0.8rem] bg-primary text-primary-foreground">
        <Icon className="size-5.5" aria-hidden />
      </span>
      <span className="flex flex-col gap-1">
        <span className="text-[1.0625rem] font-bold text-foreground">
          {title}
        </span>
        {lines.map((line) => (
          <span key={line} className="text-sm text-muted-foreground">
            {line}
          </span>
        ))}
      </span>
    </li>
  );
}

function RewardSummaryCard({ terms }: { terms: ReferralTerms }) {
  const { seeker, provider } = terms;

  return (
    <div className="flex flex-col gap-4.5 rounded-3xl border bg-accent/60 px-4.5 pt-5.5 pb-6 lg:px-7 lg:pt-7 lg:pb-7.5">
      <h2 className="text-2xl font-bold text-foreground lg:text-[1.75rem]">
        Reward Summary
      </h2>
      <ul className="flex flex-col gap-3.5">
        <SummaryRow
          icon={Users}
          title="Service Seeker"
          lines={[
            `${seeker.registrationReward} welcome credit (after ${seeker.minimum}+ spend)`,
            `${seeker.referralReward} per successful referral`,
          ]}
        />
        <SummaryRow
          icon={BriefcaseBusiness}
          title="Service Provider"
          lines={[
            `${provider.registrationReward} registration bonus (after ${provider.minimum}+ jobs)`,
            `${provider.referralReward} per successful referral`,
          ]}
        />
      </ul>
      <p className="flex items-start gap-3 rounded-2xl bg-primary/10 px-4.5 py-4 text-sm">
        <Info className="size-5.5 shrink-0 text-primary" aria-hidden />
        <span className="text-foreground/85">
          <strong className="font-bold text-foreground">
            Registration alone does not earn the reward.{" "}
          </strong>
          Complete {terms.both("minimum")} in eligible jobs to unlock it.
          Rewards are paid after {terms.both("holdingPeriod")}, subject to
          verification.
        </span>
      </p>
    </div>
  );
}

function KeyRulesCard({ terms }: { terms: ReferralTerms }) {
  const holding = terms.both("holdingPeriod");
  const rules: { icon: LucideIcon; text: string }[] = [
    { icon: CircleCheck, text: "Unlock your referral link upon registration." },
    {
      icon: CircleCheck,
      text: `Rewards become available ${holding} after successful completion.`,
    },
    {
      icon: CircleCheck,
      text: `Eligible tasks must be completed and worth at least ${MIN_TASK_VALUE} each.`,
    },
    {
      icon: CircleCheck,
      text: `Referrals must complete ${terms.both("minimum")} in eligible tasks to unlock rewards.`,
    },
    { icon: Ban, text: "No self-referrals." },
    {
      icon: Ban,
      text: "No rewards for accounts with suspicious or matching identifiers (same payment method, device or identity).",
    },
    {
      icon: ShieldCheck,
      text: `Rewards are subject to verification, risk checks and a ${terms.both("holdingPeriodShort")} hold.`,
    },
    {
      icon: InfinityIcon,
      text: "Unlimited referrals, subject to Taskora's reward and anti-abuse rules.",
    },
  ];

  return (
    <div className="flex flex-col gap-2 rounded-3xl border bg-card px-4.5 pt-5.5 pb-6 shadow-xl shadow-primary/5 lg:px-7 lg:pt-7 lg:pb-7.5">
      <h2 className="text-2xl font-bold text-foreground lg:text-[1.75rem]">
        Key Rules
      </h2>
      <ul className="divide-y">
        {rules.map(({ icon: Icon, text }) => (
          <li
            key={text}
            className="flex items-start gap-3 py-2.5 text-[0.95rem] text-foreground lg:py-3.25"
          >
            <Icon className="size-5.5 shrink-0 text-primary" aria-hidden />
            {text}
          </li>
        ))}
      </ul>
    </div>
  );
}

/** Reward summary next to the programme's key rules. */
export function ReferralSummary({ terms }: { terms: ReferralTerms }) {
  return (
    <section className="px-5 pt-11 sm:px-6 lg:px-12 lg:pt-21">
      <div className="mx-auto grid max-w-300 gap-5 md:grid-cols-2 lg:gap-6">
        <RewardSummaryCard terms={terms} />
        <KeyRulesCard terms={terms} />
      </div>
    </section>
  );
}
