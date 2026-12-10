import { formatSnakeCase } from "@/lib/format";
import type { T_status_rail_step } from "@/types/seeker";
import { cn } from "cn";
import { Check } from "lucide-react";

type ServiceStatusStepperProps = {
  steps: T_status_rail_step[];
};

/** The service's progress: posted → … → completed (CustomStepper in Flutter). */
export function ServiceStatusStepper({ steps }: ServiceStatusStepperProps) {
  if (steps.length === 0) return null;

  return (
    <ol className="flex w-full items-start overflow-x-auto pb-1">
      {steps.map((step, index) => {
        const done = step.state === "completed";
        const active = step.state === "active";
        return (
          <li
            key={step.step}
            aria-current={active ? "step" : undefined}
            className="flex min-w-20 flex-1 flex-col items-center gap-2 text-center last:flex-none"
          >
            <div className="flex w-full items-center">
              <span
                className={cn(
                  "flex size-8 shrink-0 items-center justify-center rounded-full border-2 text-sm font-semibold",
                  done && "border-primary bg-primary text-primary-foreground",
                  active && "border-primary bg-accent text-primary",
                  !done && !active && "border-border text-muted-foreground",
                )}
              >
                {done ? <Check className="size-4" aria-hidden /> : index + 1}
              </span>
              {index < steps.length - 1 && (
                <span
                  aria-hidden
                  className={cn(
                    "h-0.5 flex-1",
                    done ? "bg-primary" : "bg-border",
                  )}
                />
              )}
            </div>
            <span
              className={cn(
                "self-start text-xs sm:text-sm",
                done || active
                  ? "font-medium text-foreground"
                  : "text-muted-foreground",
              )}
            >
              {formatSnakeCase(step.step)}
              <span className="sr-only">
                {done ? " (completed)" : active ? " (current)" : ""}
              </span>
            </span>
          </li>
        );
      })}
    </ol>
  );
}
