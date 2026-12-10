import { ChatAvatar } from "@/components/chat/chat-avatar";
import { StarRating } from "@/components/shared/star-rating";
import type { T_requested_service, T_selected_provider } from "@/types/seeker";
import { LeaveReviewDialog } from "./leave-review-dialog";

type RequestProviderSectionProps = {
  provider: T_selected_provider;
  service: T_requested_service;
};

/** The hired provider, plus "Leave a Review" once the job is completed. */
export function RequestProviderSection({
  provider,
  service,
}: RequestProviderSectionProps) {
  const name = provider.businessName || "N/A";
  const canReview = service.status === "completed" && !service.hasReviewed;

  return (
    <div className="flex flex-col gap-3 border-t pt-4 lg:flex-row lg:items-center lg:justify-between">
      <div className="flex min-w-0 items-center gap-4">
        <ChatAvatar name={name} url={provider.avatarUrl ?? undefined} />
        <div className="flex min-w-0 flex-col">
          <div className="flex flex-wrap items-center gap-x-2 gap-y-1">
            <span className="truncate text-sm font-medium text-foreground">
              {name}
            </span>
            <StarRating rating={provider.avgRating ?? 0} />
          </div>
          {provider.categoryNames?.[0] && (
            <span className="text-xs text-muted-foreground">
              {provider.categoryNames[0]}
            </span>
          )}
        </div>
      </div>
      {canReview && (
        <LeaveReviewDialog
          jobId={service.id}
          providerName={name}
          serviceName={service.title}
        />
      )}
    </div>
  );
}
