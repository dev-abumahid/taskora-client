import { JobStatusBadge } from "@/components/provider-jobs/job-status-badge";
import { formatCurrency } from "@/lib/format";
import type { T_job_my_bid } from "@/types/provider";

type BidStatusPanelProps = {
  bid: T_job_my_bid;
  currency?: string;
};

/** The provider's bid on a job that is no longer taking bids. */
export function BidStatusPanel({ bid, currency }: BidStatusPanelProps) {
  return (
    <aside className="flex flex-col items-start gap-3 rounded-xl border bg-muted/40 p-5">
      <JobStatusBadge status={bid.status} />
      <h2 className="text-sm font-semibold text-foreground">Your Bid Amount</h2>
      <p className="text-3xl font-bold text-primary">
        {formatCurrency(bid.price, currency)}
      </p>
    </aside>
  );
}
