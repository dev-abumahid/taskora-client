import { JobDetailLink } from "@/components/provider-jobs/job-detail-link";
import { JobSummary } from "@/components/provider-jobs/job-summary";
import type { T_my_bid } from "@/types/provider";

type BiddingBidCardProps = {
  bid: T_my_bid;
};

/**
 * A bid still waiting for the seeker. On phones the whole card opens the
 * job; from `sm` up, the "View Detail" button does.
 */
export function BiddingBidCard({ bid }: BiddingBidCardProps) {
  const { job } = bid;

  return (
    <article className="relative flex flex-col gap-4 rounded-xl border bg-card p-4 shadow-sm sm:p-5">
      <JobSummary
        jobId={job.id}
        title={job.title}
        status={bid.status}
        date={bid.createdAt}
        locationText={job.locationText}
        price={job.budgetPrice}
        currency={bid.currency}
        categoryName={job.category?.name}
        description={job.description}
      />
      <div className="hidden justify-end border-t pt-4 sm:flex">
        <JobDetailLink jobId={job.id} jobTitle={job.title} />
      </div>
    </article>
  );
}
