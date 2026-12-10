import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import { useGetMyPaymentsInfiniteQuery } from "@/redux/apis/seeker.api";
import type { T_payment_tab } from "@/types/seeker";
import { LoaderCircle } from "lucide-react";
import { PaymentCard } from "./payment-card";

type PaymentListProps = {
  status: T_payment_tab;
};

/** One tab's payments; the next page loads at the end of the list. */
export function PaymentList({ status }: PaymentListProps) {
  const {
    data,
    isLoading,
    isError,
    refetch,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetMyPaymentsInfiniteQuery(status, {
    refetchOnMountOrArgChange: true,
  });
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
      errorMessage="Failed to load payments."
      emptyMessage="No payments found."
    >
      <ul className="flex flex-col gap-4">
        {services.map((service) => (
          <li key={service.id}>
            <PaymentCard service={service} />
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
          <span className="sr-only">Loading more payments</span>
        </div>
      )}
    </QueryState>
  );
}
