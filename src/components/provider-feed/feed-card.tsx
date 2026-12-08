import { Button } from "@/components/ui/button";
import { formatCurrency, formatSnakeCase, formatTimeAgo } from "@/lib/format";
import { PATHS } from "@/routes/paths";
import type { Job } from "@/types/service";
import { CalendarDays, Clock, MapPin } from "lucide-react";
import type { ReactNode } from "react";
import { Link } from "react-router";

type FeedCardProps = {
  job: Job;
};

function Meta({ icon, children }: { icon: ReactNode; children: ReactNode }) {
  return (
    <span className="flex items-center gap-1 [&_svg]:size-3.5 [&_svg]:shrink-0">
      {icon}
      {children}
    </span>
  );
}

/**
 * One open job. On phones the whole card opens the details; from `sm` up a
 * "View Details" button does.
 */
export function FeedCard({ job }: FeedCardProps) {
  const detailsUrl = PATHS.providerFeedDetails(job.id);
  const duration = formatSnakeCase(job.serviceDuration);

  return (
    <article className="relative flex gap-4 rounded-xl border bg-card p-4 shadow-sm transition-shadow hover:shadow-md sm:p-5">
      <div className="flex min-w-0 flex-1 flex-col gap-2">
        {job.category?.name && (
          <span className="w-fit rounded-md bg-brand-orange/15 px-2 py-1 text-[0.7rem] font-semibold text-brand-orange">
            {job.category.name}
          </span>
        )}
        <h2 className="text-base font-semibold text-foreground">
          <Link
            to={detailsUrl}
            className="after:absolute after:inset-0 after:rounded-xl focus-visible:outline-none focus-visible:after:ring-2 focus-visible:after:ring-ring/50 sm:after:hidden"
          >
            {job.title}
          </Link>
        </h2>
        {job.description && (
          <p className="line-clamp-2 text-sm text-muted-foreground">
            {job.description}
          </p>
        )}
        <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-xs text-muted-foreground">
          {job.locationText && (
            <Meta icon={<MapPin aria-hidden />}>{job.locationText}</Meta>
          )}
          <Meta icon={<Clock aria-hidden />}>
            <time dateTime={job.createdAt}>{formatTimeAgo(job.createdAt)}</time>
          </Meta>
          {duration && (
            <Meta icon={<CalendarDays aria-hidden />}>{duration}</Meta>
          )}
        </div>
      </div>

      <div className="flex shrink-0 flex-col items-end justify-between gap-3">
        <div className="text-right">
          <p className="text-lg font-bold text-primary">
            {formatCurrency(job.budgetPrice, job.currency)}
          </p>
          <p className="text-[0.7rem] text-muted-foreground">Budget</p>
        </div>
        <Button
          asChild
          className="hidden h-10 w-40 font-semibold sm:inline-flex lg:w-50"
        >
          <Link to={detailsUrl} aria-label={`View details: ${job.title}`}>
            View Details
          </Link>
        </Button>
      </div>
    </article>
  );
}
