import type { LucideIcon } from "lucide-react";

/** Tinted rounded square around a help icon. */
export function HelpIcon({ icon: Icon }: { icon: LucideIcon }) {
  return (
    <span className="flex size-10 shrink-0 items-center justify-center rounded-lg bg-primary/12 text-primary">
      <Icon className="size-5.5" aria-hidden />
    </span>
  );
}
