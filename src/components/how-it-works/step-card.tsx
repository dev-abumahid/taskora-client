import { cn } from "@/lib/utils";
import type { JourneyStep } from "./how-it-works-data";

type StepCardProps = {
  step: JourneyStep;
  number: number;
  className?: string;
};

/**
 * Step text: icon, title, intro and highlighted takeaway. The small number
 * badge next to the title is only shown on mobile (desktop shows it on the
 * centre timeline instead).
 */
export function StepCard({ step, number, className }: StepCardProps) {
  const Icon = step.icon;

  return (
    <article
      className={cn(
        "flex gap-3.5 rounded-[1.25rem] border bg-card p-4 shadow-sm shadow-primary/5 transition-all duration-200 lg:gap-4.5 lg:p-6 lg:hover:border-primary/45 lg:hover:shadow-xl",
        className,
      )}
    >
      <span className="flex size-11.5 shrink-0 items-center justify-center rounded-xl bg-accent text-primary lg:size-13.5 lg:rounded-[0.875rem]">
        <Icon className="size-5 lg:size-5.5" aria-hidden />
      </span>
      <div className="flex min-w-0 flex-col gap-2">
        <h3 className="flex items-center gap-2 text-[1.2rem] leading-tight font-bold text-primary lg:text-[1.375rem]">
          <span
            className="flex size-6 shrink-0 items-center justify-center rounded-full bg-primary text-xs text-primary-foreground lg:hidden"
            aria-hidden
          >
            {number}
          </span>
          <span className="sr-only">Step {number}: </span>
          {step.title}
        </h3>
        <p className="text-[0.97rem] leading-relaxed text-muted-foreground lg:text-base">
          {step.intro}
        </p>
        <p className="mt-1.5 rounded-xl bg-accent px-3.5 py-2.75 text-[0.94rem] leading-snug font-medium text-primary">
          {step.outro}
        </p>
      </div>
    </article>
  );
}
