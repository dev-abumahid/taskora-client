import { ChatAvatar } from "@/components/chat/chat-avatar";
import { StarRating } from "@/components/shared/star-rating";
import type { T_selected_provider } from "@/types/seeker";
import type { ReactNode } from "react";

type RequestProviderSectionProps = {
  provider: T_selected_provider;
  /** Actions shown beside the provider, e.g. "Leave a Review". */
  children?: ReactNode;
};

/** The hired provider, with the service's actions beside it. */
export function RequestProviderSection({
  provider,
  children,
}: RequestProviderSectionProps) {
  const name = provider.businessName || "N/A";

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
      {children}
    </div>
  );
}
