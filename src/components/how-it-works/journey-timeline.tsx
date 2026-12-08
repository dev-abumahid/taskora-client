import { cn } from "@/lib/utils";
import type { JourneyStep } from "./how-it-works-data";
import { StepCard } from "./step-card";

type JourneyTimelineProps = {
  steps: JourneyStep[];
};

function TimelineNumber({ number }: { number: number }) {
  return (
    <span
      aria-hidden
      className="relative z-10 flex size-11.5 items-center justify-center rounded-full border-[1.5px] border-primary/30 bg-card"
    >
      <span className="flex size-8 items-center justify-center rounded-full bg-primary text-sm font-bold text-primary-foreground">
        {number}
      </span>
    </span>
  );
}

function StepImage({
  step,
  className,
}: {
  step: JourneyStep;
  className?: string;
}) {
  return (
    <div
      className={cn("overflow-hidden rounded-[1.25rem] bg-accent", className)}
    >
      <img
        src={step.image}
        alt=""
        loading="lazy"
        className={cn(
          "size-full transition-transform duration-200 hover:scale-[0.97]",
          step.imageFit === "contain" ? "object-contain" : "object-cover",
        )}
      />
    </div>
  );
}

/**
 * Mobile: image above each card. Desktop: cards and images alternate sides
 * around a dashed centre line with numbered markers.
 */
export function JourneyTimeline({ steps }: JourneyTimelineProps) {
  return (
    <ol className="flex flex-col gap-4 lg:gap-0 lg:px-7">
      {steps.map((step, index) => {
        const number = index + 1;
        const cardFirst = index % 2 === 0;

        return (
          <li
            key={step.title}
            className="flex flex-col gap-2.5 lg:grid lg:grid-cols-[1fr_7rem_1fr] lg:gap-0"
          >
            <StepImage
              step={step}
              className={cn(
                "h-47.5 lg:mb-5 lg:h-auto lg:min-h-60",
                cardFirst ? "lg:order-3" : "lg:order-1",
              )}
            />

            <div className="relative order-2 hidden items-center justify-center lg:flex">
              <span
                aria-hidden
                className="absolute inset-y-0 left-1/2 -translate-x-1/2 border-l-[1.5px] border-dashed border-primary/40"
              />
              <TimelineNumber number={number} />
            </div>

            <StepCard
              step={step}
              number={number}
              className={cn(
                "lg:mb-5 lg:self-center",
                cardFirst ? "lg:order-1" : "lg:order-3",
              )}
            />
          </li>
        );
      })}
    </ol>
  );
}
