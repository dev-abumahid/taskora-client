import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import { ArrowRight, Gift } from "lucide-react";
import { Link } from "react-router";
import type { ReferralTerms } from "./referral-terms";

/** Closing "Start Referring Today!" banner. */
export function ReferralCta({ terms }: { terms: ReferralTerms }) {
  return (
    <section className="px-5 py-11 sm:px-6 lg:px-12 lg:py-21">
      <div className="relative mx-auto max-w-300 overflow-hidden rounded-[1.75rem] bg-linear-to-br from-brand-deep to-brand-deep-end shadow-xl shadow-brand-deep/25">
        <Gift
          aria-hidden
          className="absolute -right-5 -bottom-10 size-40 text-brand-deep-foreground/7 lg:-right-7.5 lg:-bottom-15 lg:size-57.5"
        />
        <div className="relative flex flex-col items-center gap-5 px-5.5 py-7 text-center lg:flex-row lg:gap-7 lg:px-13 lg:py-11 lg:text-left">
          <span className="flex size-15 shrink-0 items-center justify-center rounded-[1.125rem] bg-card text-primary lg:size-19 lg:rounded-[1.375rem]">
            <Gift className="size-7.5 lg:size-9.5" aria-hidden />
          </span>
          <div className="flex flex-1 flex-col gap-2">
            <h2 className="text-[1.75rem] font-bold text-brand-deep-foreground lg:text-4xl">
              Start Referring{" "}
              <span className="text-brand-highlight">Today!</span>
            </h2>
            <p className="text-[0.95rem] text-brand-deep-muted lg:text-lg">
              Reach {terms.seeker.minimum} to unlock Welcome Credit, invite
              friends and family, and earn rewards!
            </p>
          </div>
          <Button
            asChild
            className="h-13 w-full rounded-full bg-card px-7 text-[0.95rem] font-semibold text-primary hover:bg-card/90 lg:w-auto"
          >
            <Link to={PATHS.signup}>
              <ArrowRight data-icon="inline-start" />
              Share Your Referral Link
            </Link>
          </Button>
        </div>
      </div>
    </section>
  );
}
