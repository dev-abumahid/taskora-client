import { Button } from "@/components/ui/button";
import { ArrowRight, CircleCheck, Sparkles } from "lucide-react";
import { Link } from "react-router";
import { JOURNEY_BANNER, type Audience } from "./how-it-works-data";

type JourneyActionBannerProps = {
  audience: Audience;
};

/** Deep-blue call-to-action shown above the steps for the chosen audience. */
export function JourneyActionBanner({ audience }: JourneyActionBannerProps) {
  const { tag, title, description, checklist, action } =
    JOURNEY_BANNER[audience];

  return (
    <div className="relative overflow-hidden rounded-3xl bg-linear-to-br from-brand-deep to-brand-deep-end px-4 py-5 sm:px-8 sm:py-6.5">
      <span
        aria-hidden
        className="absolute -top-22.5 -right-15 size-65 rounded-full bg-brand-deep-foreground/7"
      />
      <span
        aria-hidden
        className="absolute right-35 -bottom-27.5 size-50 rounded-full bg-brand-deep-foreground/5"
      />

      <div className="relative flex flex-col gap-4 lg:flex-row lg:items-center lg:gap-5">
        <div className="flex flex-1 items-start gap-3.5 lg:items-center lg:gap-5">
          <span className="flex size-13 shrink-0 items-center justify-center rounded-[0.875rem] bg-brand-deep-foreground/15 text-brand-deep-foreground lg:size-16 lg:rounded-[1.125rem]">
            <Sparkles className="size-6.5 lg:size-8" aria-hidden />
          </span>
          <div className="flex flex-col gap-1">
            <p className="text-xs font-bold tracking-wider text-brand-deep-muted uppercase lg:text-[0.8rem]">
              {tag}
            </p>
            <h3 className="text-xl font-bold text-brand-deep-foreground lg:text-[1.8rem] lg:leading-tight">
              {title}
            </h3>
            <p className="text-[0.95rem] text-brand-deep-muted lg:text-[1.0625rem]">
              {description}
            </p>
          </div>
        </div>

        <ul className="flex flex-wrap gap-x-4 gap-y-2 border-t border-brand-deep-foreground/20 pt-4 lg:flex-col lg:gap-2 lg:border-t-0 lg:border-l lg:border-brand-deep-foreground/25 lg:px-6.5 lg:pt-0">
          {checklist.map((item) => (
            <li
              key={item}
              className="flex items-center gap-1.5 text-sm font-medium whitespace-nowrap text-brand-deep-foreground lg:gap-2 lg:text-[0.95rem]"
            >
              <CircleCheck
                className="size-4.5 fill-brand-highlight text-brand-deep lg:size-5"
                aria-hidden
              />
              {item}
            </li>
          ))}
        </ul>

        <Button
          asChild
          className="h-12 shrink-0 rounded-[0.875rem] bg-card px-7 text-base font-bold text-brand-deep-end hover:bg-card/90 hover:shadow-lg lg:h-14"
        >
          <Link to={action.to}>
            {action.label}
            <ArrowRight data-icon="inline-end" className="size-5" />
          </Link>
        </Button>
      </div>
    </div>
  );
}
