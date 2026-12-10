import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import {
  useGetNotificationsInfiniteQuery,
  useMarkNotificationReadMutation,
} from "@/redux/apis/notification.api";
import { useAppSelector } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";
import type { T_notification } from "@/types/notification";
import { LoaderCircle } from "lucide-react";
import { useNavigate } from "react-router";
import { NotificationCard } from "./notification-card";
import { conversationIdOf } from "./notification-format";

/** All notifications; opening one marks it read (and opens its chat). */
export function NotificationList() {
  const navigate = useNavigate();
  const role = useAppSelector((state) => state.auth.role);
  const [markRead] = useMarkNotificationReadMutation();
  const {
    data,
    isLoading,
    isError,
    refetch,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetNotificationsInfiniteQuery(undefined, {
    refetchOnMountOrArgChange: true,
  });
  const notifications = data?.pages.flatMap((page) => page.data.items) ?? [];
  const sentinel = useLoadMoreOnScroll({
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  });

  const open = (notification: T_notification) => {
    if (!notification.readAt) void markRead(notification.id);
    const conversationId = conversationIdOf(notification.data);
    if (conversationId) navigate(PATHS.roleMessages(role, conversationId));
  };

  return (
    <QueryState
      isLoading={isLoading}
      isError={isError}
      isEmpty={notifications.length === 0}
      onRetry={refetch}
      loading={
        <div className="flex flex-col gap-3" aria-busy="true">
          {Array.from({ length: 5 }, (_, index) => (
            <Skeleton key={index} className="h-20 rounded-xl" />
          ))}
        </div>
      }
      errorMessage="Failed to load notifications."
      emptyMessage="No notifications"
    >
      <ul className="flex flex-col gap-3">
        {notifications.map((notification) => (
          <li key={notification.id}>
            <NotificationCard notification={notification} onOpen={open} />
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
          <span className="sr-only">Loading more notifications</span>
        </div>
      )}
    </QueryState>
  );
}
