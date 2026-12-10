import { cn } from "@/lib/utils";
import type { ReactNode } from "react";

type BlogPanelProps = {
  title?: string;
  className?: string;
  children: ReactNode;
};

/** Bordered section of the article editor. */
export function BlogPanel({ title, className, children }: BlogPanelProps) {
  return (
    <section
      className={cn(
        "space-y-4 rounded-xl border bg-card p-4 sm:p-5",
        className,
      )}
    >
      {title && (
        <h3 className="text-base font-semibold text-foreground">{title}</h3>
      )}
      {children}
    </section>
  );
}
