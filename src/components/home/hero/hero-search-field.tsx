import type { LucideIcon } from "lucide-react";
import type { ReactNode } from "react";

type HeroSearchFieldProps = {
  icon: LucideIcon;
  label: string;
  htmlFor: string;
  children: ReactNode;
};

/** One labelled segment of the hero search bar (icon + label + control). */
export function HeroSearchField({
  icon: Icon,
  label,
  htmlFor,
  children,
}: HeroSearchFieldProps) {
  return (
    <div className="flex min-h-15 flex-1 items-center gap-3 px-3 py-2 md:px-4">
      <Icon className="size-6 shrink-0 text-primary" aria-hidden />
      <div className="flex min-w-0 flex-1 flex-col gap-0.5">
        <label
          htmlFor={htmlFor}
          className="text-xs font-semibold text-foreground"
        >
          {label}
        </label>
        {children}
      </div>
    </div>
  );
}
