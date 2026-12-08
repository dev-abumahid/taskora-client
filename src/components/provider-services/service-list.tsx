import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import { useGetMyServicesInfiniteQuery } from "@/redux/apis/provider.api";
import type { T_feed_query, T_service_status } from "@/types/provider";
import { LoaderCircle } from "lucide-react";
import { ServiceCard } from "./service-card";

type ServiceListProps = {
  status: T_service_status;
  filters: T_feed_query;
};

/** One tab's services; the next page loads when the end of the list is reached. */
export function ServiceList({ status, filters }: ServiceListProps) {
  const {
    data,
    isLoading,
    isError,
    refetch,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetMyServicesInfiniteQuery(
    { ...filters, status },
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
      emptyMessage={`No ${status.replaceAll("_", " ")} services found.`}
    >
      <ul className="flex flex-col gap-4">
        {services.map((service) => (
          <li key={service.id}>
            <ServiceCard service={service} />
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
          <span className="sr-only">Loading more services</span>
        </div>
      )}
    </QueryState>
  );
}
