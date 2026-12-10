import { DetailsBackButton } from "@/components/provider-feed-details/details-back-button";
import { FeedDetailsContent } from "@/components/provider-feed-details/feed-details-content";
import { FeedDetailsSkeleton } from "@/components/provider-feed-details/feed-details-skeleton";
import { QueryState } from "@/components/shared/query-state";
import { RequireAuth } from "@/components/shared/require-auth";
import { useGetJobDetailQuery } from "@/redux/apis/provider.api";
import { skipToken } from "@reduxjs/toolkit/query";
import { useParams } from "react-router";

function ProviderFeedDetails() {
  const { id } = useParams<{ id: string }>();
  const { data, isLoading, isError, error, refetch } = useGetJobDetailQuery(
    id ?? skipToken,
  );
  const notFound = isError && "status" in error && error.status === 404;
  const job = data?.data;

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex items-center gap-3">
        <DetailsBackButton />
        <p className="text-2xl font-bold text-foreground">Service Details</p>
      </div>
      <QueryState
        isLoading={isLoading}
        isError={isError && !notFound}
        isEmpty={!job}
        onRetry={refetch}
        loading={<FeedDetailsSkeleton />}
        errorMessage="Failed to load this job."
        emptyMessage="Job not found."
      >
        {job && <FeedDetailsContent job={job} />}
      </QueryState>
    </div>
  );
}

/** One feed job, with the form to bid on it (or the provider's bid status). */
export default function ProviderFeedDetailsPage() {
  return (
    <RequireAuth>
      <ProviderFeedDetails />
    </RequireAuth>
  );
}
