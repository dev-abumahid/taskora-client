import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { PATHS } from "@/routes/paths";
import { ArrowRight, Gift, Play } from "lucide-react";
import { Link } from "react-router";
import type { ReferralTerms } from "./referral-terms";

type ReferralHeroProps = {
  terms: ReferralTerms;
  onHowItWorks: () => void;
};

function RewardBadge({
  amount,
  title,
  audience,
  className,
}: {
  amount: string;
  title: string;
  audience: string;
  className?: string;
}) {
  return (
    <div
      className={cn(
        "absolute flex items-center gap-2 rounded-[0.8rem] bg-card py-2 pr-3 pl-2 shadow-xl shadow-primary/20 lg:gap-3 lg:rounded-2xl lg:py-3 lg:pr-4.5 lg:pl-3",
        className,
      )}
    >
      <span className="flex size-8.5 shrink-0 items-center justify-center rounded-[0.625rem] bg-primary text-primary-foreground lg:size-11 lg:rounded-[0.8rem]">
        <Gift className="size-4.5 lg:size-5.5" aria-hidden />
      </span>
      <span className="flex flex-col">
        <span className="text-[1.2rem] leading-tight font-bold text-foreground lg:text-[1.625rem]">
          {amount}
        </span>
        <span className="text-[0.7rem] leading-snug text-muted-foreground lg:text-[0.8rem]">
          {title}
          <br />({audience})
        </span>
      </span>
    </div>
  );
}

/** "Share Taskora. Earn Rewards Together." with the two sign-up rewards. */
export function ReferralHero({ terms, onHowItWorks }: ReferralHeroProps) {
  return (
    <section
      aria-labelledby="referral-title"
      className="bg-linear-to-b from-primary/5 to-primary/12 px-5 sm:px-6 lg:px-12"
    >
      <div className="mx-auto flex max-w-300 flex-col items-center gap-7 pt-7 pb-7.5 md:flex-row md:items-end md:gap-7.5 md:pt-0 md:pb-0">
        <div className="flex flex-1 flex-col items-start gap-4 md:py-15">
          <p className="flex items-center gap-2.5 rounded-full bg-card py-1.5 pr-4 pl-2 shadow-md shadow-primary/10">
            <span className="rounded-full bg-primary px-2.5 py-1 text-[0.7rem] font-bold tracking-wider text-primary-foreground lg:text-xs">
              REFERRAL
            </span>
            <span className="text-sm font-bold text-primary">Program</span>
          </p>

          <h1
            id="referral-title"
            className="text-[2.5rem] leading-[1.1] font-bold tracking-tight text-foreground lg:text-[4.125rem] lg:leading-[1.06]"
          >
            Share Taskora. <br />
            Earn Rewards <br />
            <span className="text-primary">Together.</span>
          </h1>

          <p className="max-w-135 text-[0.95rem] font-medium text-foreground/80 lg:text-lg">
            Use Taskora, reach {terms.seeker.minimum} threshold to unlock your
            Welcome Bonus, and earn rewards by referring friends!
          </p>

          <div className="mt-2.5 flex flex-wrap gap-2.5 lg:gap-3">
            <Button
              asChild
              className="h-12 rounded-full px-5.5 text-[0.95rem] font-semibold shadow-lg shadow-primary/30 transition-transform hover:-translate-y-0.5 lg:h-13 lg:px-7"
            >
              <Link to={PATHS.signup}>
                <ArrowRight data-icon="inline-start" />
                Start Referring
              </Link>
            </Button>
            <Button
              variant="outline"
              onClick={onHowItWorks}
              className="h-12 rounded-full border-primary px-5.5 text-[0.95rem] font-semibold text-foreground transition-transform hover:-translate-y-0.5 lg:h-13 lg:px-7 dark:border-primary"
            >
              <Play data-icon="inline-start" className="fill-current" />
              How It Works
            </Button>
          </div>
        </div>

        <div
          aria-hidden
          className="relative h-75 w-85 shrink-0 md:h-107.5 md:w-130"
        >
          <div className="absolute top-1.5 right-6 bottom-0 left-0 rounded-t-[9.375rem] bg-primary/15 md:top-2 md:right-9 md:rounded-t-[12.5rem]" />
          <div className="absolute top-4 right-0 bottom-0 left-4 overflow-hidden rounded-t-[9.375rem] md:top-5 md:left-7.5 md:rounded-t-[12.5rem]">
            <img
              src="/images/referral/hero.webp"
              alt=""
              className="size-full object-cover object-[55%_62%]"
            />
          </div>
          <RewardBadge
            amount={terms.seeker.registrationReward}
            title="Welcome Credit"
            audience="Seekers"
            className="top-5 -left-1.5 md:top-12.5 md:-left-3.5"
          />
          <RewardBadge
            amount={terms.provider.registrationReward}
            title="Registration Bonus"
            audience="Providers"
            className="top-25 -right-1.5 md:top-37.5"
          />
        </div>
      </div>
    </section>
  );
}
