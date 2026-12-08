import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetProviderFeedInfiniteQuery } from "@/redux/apis/provider.api";
import type { T_feed_query } from "@/types/provider";
import { LoaderCircle } from "lucide-react";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import { FeedCard } from "./feed-card";

type FeedListProps = {
  query: T_feed_query;
};

/** Feed results; the next page loads when the end of the list scrolls into view. */
export function FeedList({ query }: FeedListProps) {
  const {
    data,
    isLoading,
    isError,
    refetch,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetProviderFeedInfiniteQuery(query, {
    // Fresh list when coming back from a job's details (Flutter reloaded too).
    refetchOnMountOrArgChange: true,
  });
  const jobs = data?.pages.flatMap((page) => page.items) ?? [];

  const sentinel = useLoadMoreOnScroll({
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  });

  return (
    <QueryState
      isLoading={isLoading}
      isError={isError}
      isEmpty={jobs.length === 0}
      onRetry={refetch}
      loading={
        <div className="flex flex-col gap-4" aria-busy="true">
          {Array.from({ length: 4 }, (_, index) => (
            <Skeleton key={index} className="h-36 rounded-xl" />
          ))}
        </div>
      }
      errorMessage="Failed to load the feed."
      emptyMessage="No services available."
    >
      <ul className="flex flex-col gap-4">
        {jobs.map((job) => (
          <li key={job.id}>
            <FeedCard job={job} />
          </li>
        ))}
      </ul>
      <div ref={sentinel} aria-hidden />
      {isFetchingNextPage && (
        <div className="flex justify-center py-4" role="status">
          <LoaderCircle
            className="size-6 animate-spin text-primary"
            aria-hidden
          />
          <span className="sr-only">Loading more jobs</span>
        </div>
      )}
    </QueryState>
  );
}
