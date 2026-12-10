import type { T_job_detail } from "@/types/provider";
import { BidForm } from "./bid-form";
import { BidStatusPanel } from "./bid-status-panel";
import { JobDetailSection } from "./job-detail-section";

const OPEN_STATUSES = ["bidding", "posted"];

type FeedDetailsContentProps = {
  job: T_job_detail;
};

/**
 * Job details beside the bid panel. While the job takes bids the panel is
 * the bid form; once it doesn't, it shows the provider's bid and its status
 * (first on phones, so the outcome is seen straight away).
 */
export function FeedDetailsContent({ job }: FeedDetailsContentProps) {
  const isOpen = OPEN_STATUSES.includes(job.status.toLowerCase());
  const showStatus = !isOpen && Boolean(job.myBid);

  return (
    <div className="flex flex-col gap-6 rounded-xl border bg-card p-4 sm:p-6 lg:flex-row lg:items-start lg:gap-8">
      <div className="min-w-0 flex-1">
        <JobDetailSection job={job} />
      </div>
      <div
        className={showStatus ? "-order-1 lg:order-none lg:w-80" : "lg:w-80"}
      >
        {showStatus && job.myBid ? (
          <BidStatusPanel bid={job.myBid} currency={job.currency} />
        ) : (
          <BidForm jobId={job.id} myBid={job.myBid} />
        )}
      </div>
    </div>
  );
}
