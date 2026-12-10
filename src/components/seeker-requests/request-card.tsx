import { JobSummary } from "@/components/provider-jobs/job-summary";
import type { T_requested_service } from "@/types/seeker";
import { RequestBiddingSection } from "./request-bidding-section";
import { LeaveReviewDialog } from "./leave-review-dialog";
import { RequestProviderSection } from "./request-provider-section";

type RequestCardProps = {
  service: T_requested_service;
};

/**
 * A service the seeker posted, with the hired provider or the bidding
 * summary below it (ServiceDetail in Flutter).
 */
export function RequestCard({ service }: RequestCardProps) {
  return (
    <article className="relative flex flex-col gap-4 rounded-xl border bg-card p-4 shadow-sm sm:p-5">
      <JobSummary
        title={service.title}
        status={service.status}
        date={service.createdAt}
        locationText={service.locationText}
        price={service.totalBudget ?? service.budgetPrice}
        currency={service.currency ?? "AUD"}
        categoryName={service.category?.name}
        description={service.description}
      />
      {service.selectedProviderInfo && (
        <RequestProviderSection provider={service.selectedProviderInfo}>
          {service.status === "completed" && !service.hasReviewed && (
            <LeaveReviewDialog
              jobId={service.id}
              providerName={service.selectedProviderInfo.businessName || "N/A"}
              serviceName={service.title}
            />
          )}
        </RequestProviderSection>
      )}
      {service.status.toLowerCase() === "bidding" && (
        <RequestBiddingSection service={service} />
      )}
    </article>
  );
}
