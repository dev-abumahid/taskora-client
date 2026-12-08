import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import {
  ArrowRight,
  Award,
  CirclePlay,
  Wallet,
  type LucideIcon,
} from "lucide-react";
import { Link } from "react-router";
import { HERO_BADGES, PROVIDER_SIGNUP_URL } from "./become-provider-data";

function MetricCard({
  icon: Icon,
  label,
  value,
  detail,
  className,
}: {
  icon: LucideIcon;
  label: string;
  value: string;
  detail?: string;
  className: string;
}) {
  return (
    <div
      className={cn(
        "absolute flex items-center gap-2.5 rounded-[0.8rem] bg-card px-3 py-2.25 shadow-xl shadow-foreground/15 lg:gap-3.5 lg:rounded-2xl lg:px-4.5 lg:py-3.5",
        className,
      )}
    >
      <span className="flex size-9 shrink-0 items-center justify-center rounded-[0.625rem] bg-primary text-primary-foreground lg:size-11 lg:rounded-xl">
        <Icon className="size-4.5 lg:size-5.5" />
      </span>
      <span className="flex flex-col">
        <span className="text-[0.7rem] text-muted-foreground lg:text-xs">
          {label}
        </span>
        <span className="text-lg leading-tight font-bold text-foreground lg:text-2xl">
          {value}
        </span>
        {detail && (
          <span className="text-[0.7rem] font-semibold text-success lg:text-xs">
            {detail}
          </span>
        )}
      </span>
    </div>
  );
}

/** Provider photo inside an arch, with sample earnings cards (decorative). */
function HeroVisual() {
  return (
    <div
      aria-hidden
      className="relative mx-auto aspect-square w-full max-w-85 lg:max-w-115"
    >
      <div className="absolute inset-0 rounded-t-[13.75rem] rounded-br-[13.75rem] rounded-bl-[3.75rem] bg-primary/15" />
      <img
        src="/images/referral/provider.webp"
        alt=""
        className="absolute inset-0 size-full object-contain object-bottom"
      />
      <MetricCard
        icon={Wallet}
        label="Total Earnings"
        value="$3,420"
        detail="↑ 24% this month"
        className="top-6 left-1 lg:top-11 lg:-left-6"
      />
      <MetricCard
        icon={Award}
        label="Jobs Completed"
        value="12"
        className="-right-2 bottom-9 lg:-right-2.5 lg:bottom-14"
      />
    </div>
  );
}

type BecomeProviderHeroProps = { onHowItWorks: () => void };

/** "Turn Your Skills into Income with TASKORA". */
export function BecomeProviderHero({ onHowItWorks }: BecomeProviderHeroProps) {
  return (
    <section
      aria-labelledby="become-provider-title"
      className="bg-linear-to-r from-primary/5 to-primary/12 px-4 py-7 sm:px-6 lg:px-12 lg:py-16"
    >
      <div className="mx-auto flex max-w-320 flex-col-reverse gap-7 md:grid md:grid-cols-[6fr_5fr] md:items-center md:gap-10">
        <div className="flex flex-col items-start gap-5">
          <p className="flex items-center gap-2.5 rounded-full bg-card py-1.75 pr-4 pl-2 shadow-md shadow-primary/10">
            <span className="rounded-full bg-primary px-2.5 py-1 text-xs font-bold tracking-wider text-primary-foreground">
              BECOME A
            </span>
            <span className="text-sm font-bold text-primary">Provider</span>
          </p>

          <h1
            id="become-provider-title"
            className="text-[2.5rem] leading-[1.08] font-bold tracking-tight text-foreground lg:text-[3.75rem]"
          >
            Turn Your Skills <br />
            into Income <br />
            with <span className="text-primary">TASKORA</span>
          </h1>

          <p className="max-w-130 text-base font-medium text-foreground/80 lg:text-lg">
            Find local tasks, offer your services, get hired, and earn on your
            own schedule.
          </p>

          <div className="flex w-full flex-col gap-3 sm:w-auto sm:flex-row">
            <Button
              asChild
              className="h-13 rounded-full px-6.5 text-[0.95rem] font-semibold shadow-lg shadow-primary/30"
            >
              <Link to={PROVIDER_SIGNUP_URL}>
                <ArrowRight data-icon="inline-start" />
                Become a Provider
              </Link>
            </Button>
            <Button
              variant="outline"
              onClick={onHowItWorks}
              className="h-13 rounded-full border-primary px-6.5 text-[0.95rem] font-semibold text-foreground dark:border-primary"
            >
              <CirclePlay data-icon="inline-start" className="text-primary" />
              How It Works
            </Button>
          </div>

          <ul className="mt-1 flex flex-wrap gap-x-7 gap-y-2.5">
            {HERO_BADGES.map(({ icon: Icon, label }) => (
              <li
                key={label}
                className="flex items-center gap-2 text-sm font-semibold text-foreground"
              >
                <Icon className="size-4.5 text-primary" aria-hidden />
                {label}
              </li>
            ))}
          </ul>
        </div>

        <HeroVisual />
      </div>
    </section>
  );
}
