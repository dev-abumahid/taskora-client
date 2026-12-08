import { SectionHeading } from "@/components/shared/section-heading";
import { ArrowRight, Gift, Link2, Share2, UserPlus } from "lucide-react";
import type { ReactNode } from "react";
import { MIN_TASK_VALUE, type ReferralTerms } from "./referral-terms";

type JourneyStep = {
  icon: typeof UserPlus;
  title: string;
  body: ReactNode;
};

function journeySteps(terms: ReferralTerms): JourneyStep[] {
  const { seeker, provider } = terms;
  const sameMinimum = seeker.minimum === provider.minimum;

  return [
    {
      icon: UserPlus,
      title: "Sign Up",
      body: (
        <>
          Create your Seeker or Provider account. Once registered, you can share
          your unique referral link straight away.{" "}
          <strong className="font-bold text-primary">No reward yet.</strong>
        </>
      ),
    },
    {
      icon: Link2,
      title: sameMinimum ? `Reach ${seeker.minimum}` : "Reach the Minimum",
      body: `Spend ${seeker.minimum}+ (Seekers) or complete ${provider.minimum}+ (Providers) in eligible tasks, across one or more tasks. Each task must be worth at least ${MIN_TASK_VALUE}.`,
    },
    {
      icon: Gift,
      title: "Earn Your Reward",
      body: `Once you reach it, you get your ${seeker.registrationReward} Welcome Credit (Seekers) or ${provider.registrationReward} Registration Bonus (Providers), paid after ${terms.both("holdingPeriod")}, subject to verification.`,
    },
    {
      icon: Share2,
      title: "Referral Reward",
      body: `When a friend you referred also completes ${terms.both("minimum")} in eligible tasks, you earn ${seeker.referralReward} (Seekers) or ${provider.referralReward} (Providers) for each successful referral.`,
    },
  ];
}

/** Four numbered steps from sign-up to referral reward. */
export function ReferralJourney({
  terms,
  ...props
}: { terms: ReferralTerms } & React.ComponentProps<"section">) {
  const steps = journeySteps(terms);

  return (
    <section
      className="scroll-mt-6 px-5 pt-11 sm:px-6 lg:px-12 lg:pt-21"
      {...props}
    >
      <div className="mx-auto flex max-w-300 flex-col gap-7 lg:gap-11">
        <SectionHeading
          eyebrow="How It Works"
          title="Your Referral "
          highlight="Journey"
          description="Four simple steps from sign-up to rewards."
          align="center"
        />

        <ol className="grid gap-4 md:grid-cols-2 xl:grid-cols-4 xl:gap-5.5">
          {steps.map(({ icon: Icon, title, body }, index) => (
            <li key={title} className="relative flex flex-col items-center">
              <article className="relative flex h-full w-full gap-3.5 overflow-hidden rounded-[1.375rem] border bg-card px-4.5 py-5 shadow-lg shadow-primary/5 xl:min-h-72.5 xl:flex-col xl:gap-4 xl:px-5.5 xl:pt-7.5 xl:pb-6">
                <span
                  aria-hidden
                  className="absolute top-1 right-3 text-3xl leading-none font-bold text-primary/10 xl:top-2 xl:text-[2.75rem]"
                >
                  {String(index + 1).padStart(2, "0")}
                </span>
                <span className="relative flex size-13.5 shrink-0 items-center justify-center rounded-[0.95rem] bg-primary text-primary-foreground xl:size-14.5 xl:rounded-[1.05rem]">
                  <Icon className="size-6.5" aria-hidden />
                </span>
                <div className="relative flex flex-col gap-1.5 xl:gap-2.5">
                  <h3 className="text-lg font-bold text-foreground xl:text-xl">
                    <span className="sr-only">Step {index + 1}: </span>
                    {title}
                  </h3>
                  <p className="text-sm leading-relaxed text-muted-foreground xl:text-[0.95rem]">
                    {body}
                  </p>
                </div>
              </article>

              {index < steps.length - 1 && (
                <span
                  aria-hidden
                  className="z-10 -my-1 flex size-7 items-center justify-center rounded-full border bg-card text-primary shadow-md md:hidden xl:absolute xl:top-1/2 xl:-right-[1.6875rem] xl:my-0 xl:flex xl:size-8 xl:-translate-y-1/2"
                >
                  <ArrowRight className="size-4 rotate-90 xl:size-4.5 xl:rotate-0" />
                </span>
              )}
            </li>
          ))}
        </ol>
      </div>
    </section>
  );
}
