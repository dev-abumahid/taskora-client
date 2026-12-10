import { cn } from "@/lib/utils";
import type { LucideIcon } from "lucide-react";
import type { ReactNode } from "react";

type ReferralSectionCardProps = {
  title: string;
  description: string;
  icon: LucideIcon;
  className?: string;
  children: ReactNode;
};

/** Card with an icon, title and one-line description above its content. */
export function ReferralSectionCard({
  title,
  description,
  icon: Icon,
  className,
  children,
}: ReferralSectionCardProps) {
  return (
    <section
      className={cn("rounded-xl border bg-card p-5 shadow-xs", className)}
    >
      <header className="mb-5 flex items-start gap-3">
        <span className="rounded-lg bg-primary/10 p-2 text-primary">
          <Icon className="size-4.5" aria-hidden />
        </span>
        <div>
          <h2 className="font-semibold text-foreground">{title}</h2>
          <p className="text-xs text-muted-foreground">{description}</p>
        </div>
      </header>
      {children}
    </section>
  );
}
