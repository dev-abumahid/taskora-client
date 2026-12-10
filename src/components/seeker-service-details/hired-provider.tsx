import { ChatAvatar } from "@/components/chat/chat-avatar";
import { LeaveReviewDialog } from "@/components/seeker-requests/leave-review-dialog";
import { StarRating } from "@/components/shared/star-rating";
import type { T_service_detail } from "@/types/seeker";

type HiredProviderProps = {
  service: T_service_detail;
};

/** The provider of a completed service, with "Leave a Review" until reviewed. */
export function HiredProvider({ service }: HiredProviderProps) {
  const provider = service.selectedProviderInfo;
  if (!provider) return null;
  const name = provider.businessName || "N/A";

  return (
    <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
      <div className="flex min-w-0 items-center gap-3">
        <ChatAvatar
          name={name}
          url={provider.avatarUrl ?? undefined}
          className="size-12"
        />
        <div className="flex min-w-0 flex-col gap-1">
          <span className="truncate text-base font-medium text-foreground">
            {name}
          </span>
          <StarRating rating={provider.avgRating ?? 0} />
        </div>
      </div>
      {!service.hasReviewed && (
        <LeaveReviewDialog
          jobId={service.id}
          providerName={name}
          serviceName={service.title}
        />
      )}
    </div>
  );
}
