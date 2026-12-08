import { formatCurrency, formatTimeAgo } from "@/lib/format";
import type { Job } from "@/types/service";
import { cn } from "@/lib/utils";
import { Clock, MapPin } from "lucide-react";
import { Link } from "react-router";

type TaskCardProps = {
  job: Job;
  to: string;
  className?: string;
};

/** Public task summary: category, budget, title, description, place and age. */
export function TaskCard({ job, to, className }: TaskCardProps) {
  return (
    <Link
      to={to}
      className={cn(
        "flex h-50 flex-col rounded-2xl border bg-card p-4.5 shadow-md shadow-primary/5 transition-all duration-200 hover:-translate-y-0.75 hover:border-primary hover:shadow-lg hover:shadow-primary/10 focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none",
        className,
      )}
    >
      <span className="flex items-center justify-between gap-2">
        <span className="truncate rounded-lg bg-primary/8 px-2.5 py-1 text-[0.7rem] font-bold text-primary">
          {job.category?.name ?? "General"}
        </span>
        <span className="shrink-0 text-lg font-bold text-foreground">
          {formatCurrency(job.budgetPrice, job.currency)}
        </span>
      </span>

      <span className="mt-3.5 line-clamp-1 text-xl leading-tight font-semibold text-foreground">
        {job.title}
      </span>
      <span className="mt-1 line-clamp-2 text-xs leading-relaxed text-muted-foreground">
        {job.description}
      </span>

      <span className="mt-auto flex items-center justify-between gap-2 border-t pt-2.5 text-[0.7rem] text-muted-foreground">
        <span className="flex min-w-0 items-center gap-1">
          <MapPin className="size-3.5 shrink-0" aria-hidden />
          <span className="truncate">{job.locationText || "Remote"}</span>
        </span>
        <span className="flex shrink-0 items-center gap-1">
          <Clock className="size-3.5" aria-hidden />
          {formatTimeAgo(job.createdAt)}
        </span>
      </span>
    </Link>
  );
}
