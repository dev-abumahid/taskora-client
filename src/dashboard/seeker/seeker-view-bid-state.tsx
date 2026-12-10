import { AcceptOfferDialog } from "@/components/seeker-bids/accept-offer-dialog";
import { BidCard } from "@/components/seeker-bids/bid-card";
import { QueryState } from "@/components/shared/query-state";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import { useGetJobBidsInfiniteQuery } from "@/redux/apis/seeker.api";
import { PATHS } from "@/routes/paths";
import type { T_job_bid } from "@/types/seeker";
import { ArrowLeft, LoaderCircle } from "lucide-react";
import { useState } from "react";
import { useNavigate, useParams } from "react-router";

/** Bids received on one of the seeker's posted tasks (`BidsPage` in Flutter). */
export default function SeekerViewBidStatePage() {
  const { jobId = "" } = useParams<{ jobId: string }>();
  const navigate = useNavigate();
  const [selectedBid, setSelectedBid] = useState<T_job_bid | null>(null);

  const {
    data,
    isLoading,
    isError,
    refetch,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetJobBidsInfiniteQuery(jobId, {
    skip: !jobId,
    refetchOnMountOrArgChange: true,
  });

  const bids = data?.pages.flatMap((page) => page.data.items) ?? [];
  const sentinel = useLoadMoreOnScroll({
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  });

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex items-center gap-3">
        <Button
          type="button"
          variant="ghost"
          size="icon"
          aria-label="Go back"
          onClick={() => navigate(-1)}
        >
          <ArrowLeft className="size-5" />
        </Button>
        <h1 className="text-2xl font-bold text-foreground">Bids</h1>
      </div>

      <QueryState
        isLoading={isLoading}
        isError={isError || !jobId}
        isEmpty={bids.length === 0}
        onRetry={refetch}
        loading={
          <div className="flex flex-col gap-4" aria-busy="true">
            {Array.from({ length: 3 }, (_, index) => (
              <Skeleton key={index} className="h-44 rounded-xl" />
            ))}
          </div>
        }
        errorMessage="Failed to load bids."
        emptyMessage="No bids found for this job."
      >
        <ul className="flex flex-col gap-5">
          {bids.map((bid) => (
            <li key={bid.id}>
              <BidCard bid={bid} onAcceptSuccess={setSelectedBid} />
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

      <AcceptOfferDialog
        bid={selectedBid}
        open={selectedBid !== null}
        onOpenChange={(open) => {
          if (!open) setSelectedBid(null);
        }}
        onAccepted={() => navigate(PATHS.seekerActiveBidding)}
      />
    </div>
  );
}
