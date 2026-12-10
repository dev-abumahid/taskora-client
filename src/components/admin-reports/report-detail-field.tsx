import { cn } from "@/lib/utils";
import type { ReactNode } from "react";

type ReportDetailFieldProps = {
  label: string;
  children: ReactNode;
  className?: string;
};

/** A labelled box in the report details grid. */
export function ReportDetailField({
  label,
  children,
  className,
}: ReportDetailFieldProps) {
  return (
    <div
      className={cn("space-y-1 rounded-lg border bg-muted/30 p-3", className)}
    >
      <dt className="text-xs font-medium text-muted-foreground">{label}</dt>
      <dd className="text-sm break-words text-foreground">{children}</dd>
    </div>
  );
}
