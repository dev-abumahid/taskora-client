import { SectionHeading } from "@/components/shared/section-heading";
import {
  ArrowRight,
  BriefcaseBusiness,
  CircleCheck,
  Clock,
  Gift,
  User,
  type LucideIcon,
} from "lucide-react";
import type { ReferralTerms } from "./referral-terms";

type Person = { name: string; role: string };

type ExampleCardProps = {
  label: string;
  labelIcon: LucideIcon;
  referrer: Person;
  referred: Person;
  steps: string[];
  result: string;
  holdingPeriod: string;
};

function LetterAvatar({ name, role }: Person) {
  return (
    <div className="flex w-28 flex-col items-center gap-2 text-center lg:w-32.5">
      <span className="rounded-full border-2 border-primary/20 p-0.5">
        <span className="flex size-15 items-center justify-center rounded-full border-3 border-card bg-linear-to-br from-brand-deep to-brand-deep-end text-2xl font-bold text-brand-deep-foreground shadow-lg shadow-brand-deep/25 lg:size-17 lg:text-[1.75rem]">
          {name.charAt(0)}
        </span>
      </span>
      <span className="flex flex-col">
        <span className="text-[1.0625rem] font-bold text-foreground">
          {name}
        </span>
        <span className="text-[0.8rem] text-muted-foreground">{role}</span>
      </span>
    </div>
  );
}

function ExampleCard({
  label,
  labelIcon: LabelIcon,
  referrer,
  referred,
  steps,
  result,
  holdingPeriod,
}: ExampleCardProps) {
  return (
    <article className="flex flex-col gap-5 rounded-3xl border bg-card p-4.5 shadow-xl shadow-primary/5 lg:p-6.5">
      <span className="flex items-center gap-1.5 self-start rounded-full bg-primary px-3.5 py-1.75 text-[0.8rem] font-bold text-primary-foreground">
        <LabelIcon className="size-4" aria-hidden />
        {label}
      </span>

      <div className="flex items-start justify-center gap-2.5 lg:gap-4">
        <LetterAvatar {...referrer} />
        <span
          aria-label="refers"
          className="mt-5 flex size-8 shrink-0 items-center justify-center rounded-full bg-accent text-primary lg:mt-6 lg:size-9.5"
        >
          <ArrowRight className="size-4 lg:size-5" />
        </span>
        <LetterAvatar {...referred} />
      </div>

      <ol className="flex flex-col gap-1 border-t pt-4">
        {steps.map((step) => (
          <li
            key={step}
            className="flex items-start gap-2.5 py-1.5 text-[0.95rem] text-foreground lg:text-base"
          >
            <CircleCheck
              className="mt-0.5 size-5.5 shrink-0 text-primary"
              aria-hidden
            />
            {step}
          </li>
        ))}
      </ol>

      <p className="flex items-center gap-3 rounded-2xl bg-linear-to-br from-brand-deep to-brand-deep-end px-3.5 py-3.5 text-[0.95rem] font-bold text-brand-deep-foreground shadow-lg shadow-brand-deep/20 lg:px-4.5 lg:py-4 lg:text-base">
        <span className="flex size-9.5 shrink-0 items-center justify-center rounded-[0.7rem] bg-card text-primary">
          <Gift className="size-5" aria-hidden />
        </span>
        {result}
      </p>

      <p className="flex items-center gap-2 text-[0.85rem] text-muted-foreground">
        <Clock className="size-4.5 shrink-0 text-primary" aria-hidden />
        Rewards are paid after {holdingPeriod}, subject to verification.
      </p>
    </article>
  );
}

/** Worked seeker and provider referral examples. */
export function ReferralExamples({ terms }: { terms: ReferralTerms }) {
  const { seeker, provider } = terms;

  return (
    <section className="px-5 pt-11 sm:px-6 lg:px-12 lg:pt-21">
      <div className="mx-auto flex max-w-300 flex-col gap-6.5 lg:gap-10">
        <SectionHeading
          eyebrow="See It in Action"
          title="Referral "
          highlight="Examples"
          align="center"
        />
        <div className="grid gap-5 md:grid-cols-2 lg:gap-6">
          <ExampleCard
            label="Seeker Example"
            labelIcon={User}
            referrer={{ name: "Michelle", role: "(Seeker)" }}
            referred={{ name: "Charlotte", role: "(Referred Seeker)" }}
            holdingPeriod={seeker.holdingPeriod}
            steps={[
              `Michelle spends ${seeker.minimum}+ (Across any number of tasks)`,
              `Gets ${seeker.registrationReward} welcome credit`,
              "Refers Charlotte",
              `Charlotte completes ${seeker.minimum} in eligible tasks`,
            ]}
            result={`Result: Michelle earns ${seeker.referralReward} referral reward`}
          />
          <ExampleCard
            label="Provider Example"
            labelIcon={BriefcaseBusiness}
            referrer={{ name: "James", role: "(Provider)" }}
            referred={{ name: "Daniel", role: "(Referred Provider)" }}
            holdingPeriod={provider.holdingPeriod}
            steps={[
              `James completes ${provider.minimum}+ in jobs (Across any number of tasks)`,
              `Gets ${provider.registrationReward} registration bonus`,
              "Refers Daniel",
              "Daniel completes a qualifying job",
            ]}
            result={`Result: James earns ${provider.referralReward} referral reward`}
          />
        </div>
      </div>
    </section>
  );
}
