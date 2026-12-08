import { SectionContainer } from "@/components/shared/section-container";
import { SectionHeading } from "@/components/shared/section-heading";
import { ArrowRight } from "lucide-react";
import { Link } from "react-router";
import { buildExploreItems } from "./faq-data";

type FaqExploreProps = {
  referralReward?: number;
};

export function FaqExplore({ referralReward }: FaqExploreProps) {
  const items = buildExploreItems(referralReward);

  return (
    <SectionContainer className="py-11 sm:py-14 lg:py-20">
      <SectionHeading
        eyebrow="KEEP EXPLORING"
        title="Not Sure "
        highlight="Where To Go Next?"
        description="Jump straight to the page that fits what you need."
        align="center"
      />

      <div className="mt-6 grid grid-cols-2 gap-3 sm:mt-8 sm:gap-4.5 lg:grid-cols-4">
        {items.map(({ icon: Icon, title, subtitle, action, to }) => (
          <Link
            key={title}
            to={to}
            className="group flex flex-col rounded-[1.25rem] border border-border bg-card p-3.5 shadow-sm transition-all duration-200 hover:-translate-y-0.5 hover:shadow-lg sm:p-5"
          >
            <div className="flex size-10.5 items-center justify-center rounded-[0.875rem] bg-primary text-primary-foreground sm:size-12">
              <Icon aria-hidden className="size-4 sm:size-5" />
            </div>

            <h3 className="mt-3 text-[0.9375rem] font-bold text-foreground sm:mt-3.5 sm:text-lg">
              {title}
            </h3>

            <p className="mt-1 flex-1 text-xs leading-relaxed text-muted-foreground sm:text-sm">
              {subtitle}
            </p>

            <span className="mt-3.5 inline-flex items-center gap-1.5 text-[0.8125rem] font-bold text-primary sm:text-sm">
              {action}
              <ArrowRight
                aria-hidden
                className="size-3.5 transition-transform duration-200 group-hover:translate-x-0.5"
              />
            </span>
          </Link>
        ))}
      </div>
    </SectionContainer>
  );
}
