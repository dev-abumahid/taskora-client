import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import { useGetPaymentsInfiniteQuery } from "@/redux/apis/payment.api";
import type { T_payment_status } from "@/types/payment";
import { LoaderCircle } from "lucide-react";
import { PaymentTable } from "./payment-table";

/** One tab's payments in a card; the next page loads at the end. */
export function PaymentList({ status }: { status: T_payment_status }) {
  const {
    data,
    isLoading,
    isError,
    refetch,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetPaymentsInfiniteQuery(
    { status },
    { refetchOnMountOrArgChange: true },
  );
  const payments = data?.pages.flatMap((page) => page.items) ?? [];
  const sentinel = useLoadMoreOnScroll({
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  });

  return (
    <div className="overflow-hidden rounded-xl border bg-card">
      <QueryState
        isLoading={isLoading}
        isError={isError}
        isEmpty={payments.length === 0}
        onRetry={refetch}
        loading={
          <div className="flex flex-col gap-3 p-4" aria-busy="true">
            {Array.from({ length: 5 }, (_, index) => (
              <Skeleton key={index} className="h-10 rounded-lg" />
            ))}
          </div>
        }
        errorMessage="Failed to load payments."
        emptyMessage="No payments found."
      >
        <PaymentTable payments={payments} status={status} />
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
    </div>
  );
}
