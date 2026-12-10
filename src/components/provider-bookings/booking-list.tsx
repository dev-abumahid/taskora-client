import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import { useGetMyBookingsInfiniteQuery } from "@/redux/apis/booking.api";
import { LoaderCircle } from "lucide-react";
import { BookingTable } from "./booking-table";
import type { BookingTab } from "./booking-tabs-config";

type BookingListProps = {
  tab: BookingTab;
  role?: "provider" | "seeker";
};

/** One tab's bookings; the next page loads when the end of the table is reached. */
export function BookingList({ tab, role = "provider" }: BookingListProps) {
  const {
    data,
    isLoading,
    isError,
    refetch,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetMyBookingsInfiniteQuery(tab === "all" ? undefined : tab, {
    refetchOnMountOrArgChange: true,
  });
  const bookings = data?.pages.flatMap((page) => page.items) ?? [];
  const sentinel = useLoadMoreOnScroll({
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  });

  return (
    <QueryState
      isLoading={isLoading}
      isError={isError}
      isEmpty={bookings.length === 0}
      onRetry={refetch}
      loading={
        <div className="flex flex-col gap-2" aria-busy="true">
          {Array.from({ length: 6 }, (_, index) => (
            <Skeleton key={index} className="h-12 rounded-lg" />
          ))}
        </div>
      }
      errorMessage="Failed to load bookings."
      emptyMessage="No bookings found."
    >
      <div className="overflow-hidden rounded-xl border bg-card">
        <BookingTable bookings={bookings} role={role} />
      </div>
      <div ref={sentinel} aria-hidden />
      {isFetchingNextPage && (
        <div className="flex justify-center py-4" role="status">
          <LoaderCircle
            className="size-6 animate-spin text-primary"
            aria-hidden
          />
          <span className="sr-only">Loading more bookings</span>
        </div>
      )}
    </QueryState>
  );
}
