import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import {
  ArrowRight,
  BriefcaseBusiness,
  CalendarClock,
  Wallet,
} from "lucide-react";
import { Link } from "react-router";
import { SectionContainer } from "@/components/shared/section-container";
import { SectionHeading } from "@/components/shared/section-heading";
import { EarningsCard, JobRequestCard } from "./freedom-floating-cards";

const BENEFITS = [
  {
    icon: BriefcaseBusiness,
    title: "Find Local Jobs",
    description: "Get tasks from people near you.",
  },
  {
    icon: CalendarClock,
    title: "Work on Your Schedule",
    description: "Choose the jobs that fit your time.",
  },
  {
    icon: Wallet,
    title: "Grow Your Income",
    description: "Build your reputation and get more opportunities.",
  },
];

/** Deep-blue banner inviting people to join as a provider. */
export function FreedomToChooseSection() {
  return (
    <SectionContainer>
      <div className="grid gap-10 rounded-3xl bg-linear-to-br from-brand-deep to-brand-deep-end p-6 sm:p-10 lg:grid-cols-2 lg:gap-12 lg:rounded-[2.125rem] lg:p-16">
        <div className="flex flex-col items-start gap-6 lg:justify-center">
          <SectionHeading
            eyebrow="Freedom to Choose"
            title="Pick the Work That "
            highlight="Works for You."
            description="Join Taskora as a provider, find local jobs, and grow your income on your own schedule."
            tone="inverse"
          />

          <ul className="flex flex-col gap-4">
            {BENEFITS.map(({ icon: Icon, title, description }) => (
              <li key={title} className="flex items-center gap-3">
                <span className="flex size-10 shrink-0 items-center justify-center rounded-lg bg-card text-primary">
                  <Icon className="size-5" aria-hidden />
                </span>
                <span className="flex flex-col">
                  <span className="text-base font-bold text-brand-deep-foreground">
                    {title}
                  </span>
                  <span className="text-xs font-semibold text-brand-deep-muted">
                    {description}
                  </span>
                </span>
              </li>
            ))}
          </ul>

          <Button
            asChild
            className="h-11 bg-card px-5 text-base font-bold text-primary hover:bg-card/90"
          >
            <Link to={`${PATHS.signup}?role=provider`}>
              Join as a Provider
              <ArrowRight data-icon="inline-end" className="size-5" />
            </Link>
          </Button>
        </div>

        <div className="relative">
          <img
            src="/images/freedom-to-choose.png"
            alt="A Taskora provider at work"
            loading="lazy"
            className="h-65 w-full rounded-3xl object-cover lg:h-112.5"
          />
          <JobRequestCard className="absolute top-9 -right-6 hidden lg:flex" />
          <EarningsCard className="absolute bottom-5 -left-16 hidden lg:flex" />
          <div className="mt-4 flex flex-wrap justify-center gap-4 lg:hidden">
            <JobRequestCard />
            <EarningsCard />
          </div>
        </div>
      </div>
    </SectionContainer>
  );
}
