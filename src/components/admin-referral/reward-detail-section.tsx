import type { LucideIcon } from "lucide-react";
import type { ReactNode } from "react";

type RewardDetailSectionProps = {
  title: string;
  icon: LucideIcon;
  aside?: ReactNode;
  children: ReactNode;
};

/** Bordered block of the reward details with an icon heading. */
export function RewardDetailSection({
  title,
  icon: Icon,
  aside,
  children,
}: RewardDetailSectionProps) {
  return (
    <section className="space-y-3 rounded-xl border p-4">
      <div className="flex items-center justify-between gap-2">
        <h3 className="flex items-center gap-2 text-sm font-semibold text-foreground">
          <span className="rounded-md bg-muted p-1.5 text-muted-foreground">
            <Icon className="size-4" aria-hidden />
          </span>
          {title}
        </h3>
        {aside}
      </div>
      {children}
    </section>
  );
}
