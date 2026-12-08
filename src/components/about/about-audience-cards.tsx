import { SectionHeading } from "@/components/shared/section-heading";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { PATHS } from "@/routes/paths";
import { ArrowRight, User, Wrench, type LucideIcon } from "lucide-react";
import { Link } from "react-router";

type AudienceCardProps = {
  icon: LucideIcon;
  eyebrow: string;
  title: string;
  description: string;
  cta: string;
  to: string;
  inverse?: boolean;
};

function AudienceCard({
  icon: Icon,
  eyebrow,
  title,
  description,
  cta,
  to,
  inverse = false,
}: AudienceCardProps) {
  return (
    <article
      className={cn(
        "flex flex-col items-start gap-3 rounded-[1.375rem] px-5 py-6 md:rounded-[1.75rem] md:px-9 md:pt-9 md:pb-8",
        inverse
          ? "bg-linear-to-br from-brand-deep to-brand-deep-end text-brand-deep-foreground shadow-xl shadow-brand-deep/25"
          : "border bg-accent/60",
      )}
    >
      <span
        className={cn(
          "mb-2 flex size-14 items-center justify-center rounded-2xl",
          inverse
            ? "bg-brand-deep-foreground/15 text-brand-deep-foreground"
            : "bg-card text-primary shadow-md shadow-foreground/10",
        )}
      >
        <Icon className="size-5.5" aria-hidden />
      </span>
      <p
        className={cn(
          "text-xs font-extrabold tracking-[0.15em] md:text-sm",
          inverse ? "text-brand-highlight" : "text-primary",
        )}
      >
        {eyebrow}
      </p>
      <h3
        className={cn(
          "text-2xl font-bold md:text-[1.75rem]",
          !inverse && "text-foreground",
        )}
      >
        {title}
      </h3>
      <p
        className={cn(
          "leading-relaxed",
          inverse ? "text-brand-deep-muted" : "text-foreground/80",
        )}
      >
        {description}
      </p>
      <Button
        asChild
        className={cn(
          "mt-auto h-12 rounded-xl px-6 font-semibold",
          inverse && "bg-card text-brand-deep-end hover:bg-card/90",
        )}
      >
        <Link to={to}>
          {cta}
          <ArrowRight data-icon="inline-end" />
        </Link>
      </Button>
    </article>
  );
}

/** "One Platform. Two Ways to Grow." seeker and provider cards. */
export function AboutAudienceCards() {
  return (
    <section className="px-4 pt-11 sm:px-6 lg:px-12 lg:pt-21">
      <div className="mx-auto flex max-w-300 flex-col gap-7 md:gap-10">
        <SectionHeading
          eyebrow="Built for Everyone"
          title="One Platform. "
          highlight="Two Ways to Grow."
          description="Find the right help or turn your skills into opportunities."
          align="center"
        />
        <div className="grid gap-4 md:grid-cols-2 md:gap-6">
          <AudienceCard
            icon={User}
            eyebrow="FOR SERVICE SEEKERS"
            title="Find the right help, fast"
            description="Post a task, compare provider bids and get everyday tasks, home jobs and more done with confidence."
            cta="Post a Task"
            to={PATHS.postTask}
          />
          <AudienceCard
            inverse
            icon={Wrench}
            eyebrow="FOR SERVICE PROVIDERS"
            title="Turn your skills into opportunities"
            description="Find tasks that match your skills and earn opportunities in your own time."
            cta="Become a Provider"
            to={PATHS.becomeProvider}
          />
        </div>
      </div>
    </section>
  );
}
