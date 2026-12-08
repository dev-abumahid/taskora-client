import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import { useGetMyBidsInfiniteQuery } from "@/redux/apis/bid.api";
import type { T_bid_status, T_feed_query } from "@/types/provider";
import { LoaderCircle } from "lucide-react";
import { BiddingBidCard } from "./bidding-bid-card";
import { DecidedBidCard } from "./decided-bid-card";

type BidListProps = {
  status: T_bid_status;
  filters: T_feed_query;
};

/** One tab's bids; the next page loads when the end of the list is reached. */
export function BidList({ status, filters }: BidListProps) {
  const {
    data,
    isLoading,
    isError,
    refetch,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetMyBidsInfiniteQuery(
    { ...filters, bidStatus: status },
    { refetchOnMountOrArgChange: true },
  );
  const bids = data?.pages.flatMap((page) => page.data.items) ?? [];
  const sentinel = useLoadMoreOnScroll({
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  });

  return (
    <QueryState
      isLoading={isLoading}
      isError={isError}
      isEmpty={bids.length === 0}
      onRetry={refetch}
      loading={
        <div className="flex flex-col gap-4" aria-busy="true">
          {Array.from({ length: 3 }, (_, index) => (
            <Skeleton key={index} className="h-40 rounded-xl" />
          ))}
        </div>
      }
      errorMessage="Error loading bids."
      emptyMessage={`No ${status} bids found.`}
    >
      <ul className="flex flex-col gap-4">
        {bids.map((bid) => (
          <li key={bid.id}>
            {status === "bidding" ? (
              <BiddingBidCard bid={bid} />
            ) : (
              <DecidedBidCard bid={bid} />
            )}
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
          <span className="sr-only">Loading more bids</span>
        </div>
      )}
    </QueryState>
  );
}
