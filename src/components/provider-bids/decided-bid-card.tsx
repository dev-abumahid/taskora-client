import { formatTimeAgo } from "@/lib/format";
import type { T_my_bid } from "@/types/provider";
import { Clock, MapPin } from "lucide-react";
import { JobDetailLink } from "@/components/provider-jobs/job-detail-link";
import { JobStatusBadge } from "@/components/provider-jobs/job-status-badge";

type DecidedBidCardProps = {
  bid: T_my_bid;
};

/** An accepted or declined bid: job, place, when it was decided, and seeker. */
export function DecidedBidCard({ bid }: DecidedBidCardProps) {
  const { job } = bid;
  const decidedAt = bid.updatedAt ?? bid.createdAt;

  return (
    <article className="flex flex-col gap-4 rounded-xl border bg-card p-4 shadow-sm sm:flex-row sm:items-center sm:justify-between sm:p-5">
      <div className="flex min-w-0 flex-col gap-3">
        <div className="flex min-w-0 items-center gap-3">
          <h2 className="truncate text-lg font-semibold text-foreground">
            {job.title}
          </h2>
          <JobStatusBadge status={bid.status} />
        </div>
        <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-sm font-medium text-muted-foreground">
          <span className="flex items-center gap-1.5">
            <MapPin className="size-4 shrink-0" aria-hidden />
            {job.locationText || "N/A"}
          </span>
          <span className="flex items-center gap-1.5">
            <Clock className="size-4 shrink-0" aria-hidden />
            {decidedAt ? (
              <time dateTime={decidedAt}>{formatTimeAgo(decidedAt)}</time>
            ) : (
              "N/A"
            )}
          </span>
        </div>
      </div>

      <div className="flex shrink-0 flex-col gap-3 sm:flex-row sm:items-center sm:gap-4">
        <p className="text-sm text-muted-foreground">
          Posted by{" "}
          <span className="font-semibold text-primary">
            {bid.seekerName || "N/A"}
          </span>
        </p>
        <JobDetailLink jobId={job.id} jobTitle={job.title} />
      </div>
    </article>
  );
}
