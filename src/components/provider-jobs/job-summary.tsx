import { formatCurrency, formatDate } from "@/lib/format";
import { PATHS } from "@/routes/paths";
import { MapPin } from "lucide-react";
import { Link } from "react-router";
import { JobStatusBadge } from "./job-status-badge";

type JobSummaryProps = {
  jobId: string;
  title: string;
  status: string;
  date?: string;
  locationText?: string;
  price?: number;
  currency?: string;
  categoryName?: string;
  description?: string;
};

/**
 * Title, date and status, then location | price | category and the
 * description (ServiceListItemInfo in Flutter). Put it in a `relative`
 * card: on phones the title's link covers the whole card.
 */
export function JobSummary({
  jobId,
  title,
  status,
  date,
  locationText,
  price,
  currency,
  categoryName,
  description,
}: JobSummaryProps) {
  return (
    <div className="flex flex-col gap-4">
      <div className="flex flex-wrap items-start justify-between gap-x-4 gap-y-2">
        <div className="flex min-w-0 flex-col gap-1 sm:flex-row sm:items-center sm:gap-3">
          <h2 className="text-lg font-semibold text-foreground">
            <Link
              to={PATHS.providerFeedDetails(jobId)}
              className="after:absolute after:inset-0 after:rounded-xl focus-visible:outline-none focus-visible:after:ring-2 focus-visible:after:ring-ring/50 sm:after:hidden"
            >
              {title}
            </Link>
          </h2>
          {date && (
            <time dateTime={date} className="text-sm text-muted-foreground">
              {formatDate(date)}
            </time>
          )}
        </div>
        <JobStatusBadge status={status} />
      </div>

      <div className="flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-muted-foreground">
        <span className="flex items-center gap-1.5">
          <MapPin className="size-4 shrink-0" aria-hidden />
          {locationText || "N/A"}
        </span>
        <span aria-hidden className="h-4 w-px bg-border" />
        <span>{formatCurrency(price ?? 0, currency)}</span>
        <span aria-hidden className="h-4 w-px bg-border" />
        <span className="font-medium text-primary">
          {categoryName || "N/A"}
        </span>
      </div>

      <p className="text-sm text-muted-foreground">{description || "N/A"}</p>
    </div>
  );
}
