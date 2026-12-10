import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import { useGetMyRequestsInfiniteQuery } from "@/redux/apis/seeker.api";
import type { T_feed_query } from "@/types/provider";
import type { T_requested_services_status } from "@/types/seeker";
import { LoaderCircle } from "lucide-react";
import { Link } from "react-router";
import { RequestCard } from "./request-card";

type RequestListProps = {
  status: T_requested_services_status;
  filters: T_feed_query;
  emptyMessage?: string;
};

/** One tab's requested services; the next page loads at the end of the list. */
export function RequestList({
  status,
  filters,
  emptyMessage = "No services found.",
}: RequestListProps) {
  const { search, categoryId, locationText } = filters;
  const {
    data,
    isLoading,
    isError,
    refetch,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetMyRequestsInfiniteQuery(
    { search, categoryId, locationText, status },
    { refetchOnMountOrArgChange: true },
  );
  const services = data?.pages.flatMap((page) => page.data.items) ?? [];
  const sentinel = useLoadMoreOnScroll({
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  });

  return (
    <QueryState
      isLoading={isLoading}
      isError={isError}
      isEmpty={services.length === 0}
      onRetry={refetch}
      loading={
        <div className="flex flex-col gap-4" aria-busy="true">
          {Array.from({ length: 3 }, (_, index) => (
            <Skeleton key={index} className="h-44 rounded-xl" />
          ))}
        </div>
      }
      errorMessage="Failed to load services."
      emptyMessage={emptyMessage}
    >
      <ul className="flex flex-col gap-4">
        {services.map((service) => (
          <Link
            to={`/dashboard/seeker/requested-service/${service?.id}`}
            key={service.id}
          >
            <RequestCard service={service} />
          </Link>
        ))}
      </ul>
      <div ref={sentinel} aria-hidden />
      {isFetchingNextPage && (
        <div className="flex justify-center py-4" role="status">
          <LoaderCircle
            className="size-6 animate-spin text-primary"
            aria-hidden
          />
          <span className="sr-only">Loading more services</span>
        </div>
      )}
    </QueryState>
  );
}
