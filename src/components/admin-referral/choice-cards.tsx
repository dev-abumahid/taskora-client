import { cn } from "@/lib/utils";
import type { LucideIcon } from "lucide-react";
import type { UseFormRegisterReturn } from "react-hook-form";

export type T_choice = {
  value: string;
  title: string;
  subtitle: string;
  icon?: LucideIcon;
};

type ChoiceCardsProps = {
  legend: string;
  choices: T_choice[];
  /** `register(name)` of the form field the radios write to. */
  registration: UseFormRegisterReturn;
  className?: string;
};

/** Radio buttons drawn as selectable cards. */
export function ChoiceCards({
  legend,
  choices,
  registration,
  className,
}: ChoiceCardsProps) {
  return (
    <fieldset className="space-y-2">
      <legend className="mb-2 text-sm font-medium text-foreground">
        {legend}
      </legend>
      <div className={cn("grid gap-2 sm:grid-cols-3", className)}>
        {choices.map(({ value, title, subtitle, icon: Icon }) => (
          <label
            key={value || title}
            className="flex cursor-pointer flex-col gap-1 rounded-lg border p-3 transition-colors hover:bg-muted/50 has-checked:border-primary has-checked:bg-primary/5 has-focus-visible:ring-3 has-focus-visible:ring-ring/50"
          >
            <input
              type="radio"
              value={value}
              className="peer sr-only"
              {...registration}
            />
            {Icon && (
              <Icon
                className="size-4 text-muted-foreground peer-checked:text-primary"
                aria-hidden
              />
            )}
            <span className="text-sm font-semibold text-foreground peer-checked:text-primary">
              {title}
            </span>
            <span className="text-xs text-muted-foreground">{subtitle}</span>
          </label>
        ))}
      </div>
    </fieldset>
  );
}
