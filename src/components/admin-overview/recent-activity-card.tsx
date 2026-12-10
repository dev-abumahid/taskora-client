import { QueryState } from "@/components/shared/query-state";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Skeleton } from "@/components/ui/skeleton";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import { useGetAuditLogsInfiniteQuery } from "@/redux/apis/admin.api";
import type { T_audit_log_item } from "@/types/admin";
import { History, Loader2 } from "lucide-react";

const dateTime = new Intl.DateTimeFormat("en-AU", {
  month: "short",
  day: "2-digit",
  year: "numeric",
  hour: "2-digit",
  minute: "2-digit",
});

/** Latest audit log entries; loads more as the list is scrolled. */
export function RecentActivityCard() {
  const {
    data,
    isLoading,
    isError,
    refetch,
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  } = useGetAuditLogsInfiniteQuery();
  const items = data?.pages.flatMap((page) => page.data.items) ?? [];
  const sentinel = useLoadMoreOnScroll({
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  });

  return (
    <Card className="gap-0 py-0">
      <CardHeader className="border-b py-4">
        <CardTitle className="text-base font-semibold">
          Recent Activity
        </CardTitle>
      </CardHeader>
      <CardContent className="px-0">
        <QueryState
          isLoading={isLoading}
          isError={isError && items.length === 0}
          isEmpty={items.length === 0}
          onRetry={refetch}
          loading={
            <div className="space-y-3 p-4" aria-busy="true">
              {Array.from({ length: 5 }, (_, index) => (
                <Skeleton key={index} className="h-14 rounded-lg" />
              ))}
            </div>
          }
          errorMessage="We couldn't load recent activity."
          emptyMessage="No recent activities found."
        >
          <div className="max-h-96 overflow-y-auto">
            <ul className="divide-y">
              {items.map((item, index) => (
                <ActivityRow key={`${item.createdAt}-${index}`} item={item} />
              ))}
            </ul>
            <div ref={sentinel} aria-hidden className="h-px" />
            {isFetchingNextPage && (
              <div className="flex justify-center py-3">
                <Loader2
                  className="size-5 animate-spin text-muted-foreground"
                  aria-label="Loading more activity"
                />
              </div>
            )}
          </div>
        </QueryState>
      </CardContent>
    </Card>
  );
}

function ActivityRow({ item }: { item: T_audit_log_item }) {
  const date = new Date(item.createdAt);

  return (
    <li className="flex items-center gap-3 px-4 py-3 sm:px-5">
      <Avatar className="size-10 rounded-lg">
        {item.actorAvatarUrl && (
          <AvatarImage src={item.actorAvatarUrl} alt="" />
        )}
        <AvatarFallback className="rounded-lg bg-muted text-muted-foreground">
          <History className="size-5" aria-hidden />
        </AvatarFallback>
      </Avatar>
      <div className="min-w-0 flex-1">
        <p className="truncate text-sm font-medium text-foreground">
          {item.actorName}
        </p>
        <p className="text-sm text-muted-foreground">
          {item.action || "Action not describable"}
        </p>
        <time
          dateTime={item.createdAt}
          className="mt-0.5 block text-xs text-muted-foreground sm:hidden"
        >
          {Number.isNaN(date.getTime()) ? "" : dateTime.format(date)}
        </time>
      </div>
      <time
        dateTime={item.createdAt}
        className="hidden shrink-0 text-xs text-muted-foreground sm:block"
      >
        {Number.isNaN(date.getTime()) ? "" : dateTime.format(date)}
      </time>
    </li>
  );
}
