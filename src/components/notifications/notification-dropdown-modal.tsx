import { HeaderIconBadge } from "@/components/shared/header-icon-badge";
import { Button } from "@/components/ui/button";
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@/components/ui/popover";
import { Skeleton } from "@/components/ui/skeleton";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import {
  useGetNotificationsInfiniteQuery,
  useMarkAllNotificationsReadMutation,
  useMarkNotificationReadMutation,
} from "@/redux/apis/notification.api";
import { useAppSelector } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";
import type { T_notification } from "@/types/notification";
import { Bell, CheckCheck, LoaderCircle } from "lucide-react";
import { useState } from "react";
import { Link } from "react-router";
import { NotificationDropdownTile } from "./notification-dropdown-tile";
import { useNotificationBadge } from "./use-notification-badge";

function NotificationDropdownList() {
  const [markRead] = useMarkNotificationReadMutation();
  const {
    data,
    isLoading,
    isError,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetNotificationsInfiniteQuery(undefined, {
    // Fresh list every time the dropdown opens, as in the Flutter app.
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
  };

  if (isLoading) {
    return (
      <div className="flex flex-col gap-3 p-4" aria-busy="true">
        {Array.from({ length: 3 }, (_, index) => (
          <Skeleton key={index} className="h-14 rounded-lg" />
        ))}
      </div>
    );
  }
  if (isError || notifications.length === 0) {
    return (
      <p
        role={isError ? "alert" : "status"}
        className="p-8 text-center text-sm text-muted-foreground"
      >
        {isError ? "Failed to load notifications" : "No notifications yet"}
      </p>
    );
  }
  return (
    <div className="min-h-0 flex-1 overflow-y-auto">
      <ul className="divide-y">
        {notifications.map((notification) => (
          <li key={notification.id}>
            <NotificationDropdownTile
              notification={notification}
              onOpen={open}
            />
          </li>
        ))}
      </ul>
      <div ref={sentinel} aria-hidden />
      {isFetchingNextPage && (
        <div className="flex justify-center py-2" role="status">
          <LoaderCircle
            className="size-4 animate-spin text-primary"
            aria-hidden
          />
          <span className="sr-only">Loading more</span>
        </div>
      )}
    </div>
  );
}

type NotificationDropdownModalProps = {
  /** Classes for the header icon button. */
  triggerClassName?: string;
};

/**
 * The header's bell with its unread badge; opens the latest notifications.
 * A tap marks one read; the tick icon marks all read.
 */
export function NotificationDropdownModal({
  triggerClassName,
}: NotificationDropdownModalProps) {
  const [open, setOpen] = useState(false);
  const role = useAppSelector((state) => state.auth.role);
  const unread = useNotificationBadge();
  const [markAllRead, { isLoading: isMarkingAll }] =
    useMarkAllNotificationsReadMutation();

  return (
    <Popover open={open} onOpenChange={setOpen}>
      <PopoverTrigger asChild>
        <button
          type="button"
          aria-label={
            unread > 0 ? `Notifications, ${unread} unread` : "Notifications"
          }
          title="Notifications"
          className={triggerClassName}
        >
          <span className="relative">
            <Bell className="size-5" />
            <HeaderIconBadge count={unread} />
          </span>
        </button>
      </PopoverTrigger>
      <PopoverContent
        align="end"
        sideOffset={8}
        collisionPadding={12}
        className="flex max-h-[min(26.25rem,var(--radix-popover-content-available-height))] w-[min(22.5rem,calc(100vw-1.5rem))] flex-col gap-0 overflow-hidden p-0"
      >
        <div className="flex items-center gap-2 border-b py-2 pr-2 pl-4">
          <h2 className="flex-1 text-base font-semibold text-foreground">
            Notifications
          </h2>
          <Button
            variant="ghost"
            size="icon-sm"
            onClick={() => void markAllRead()}
            disabled={isMarkingAll}
            aria-label="Mark all as read"
            title="Mark all as read"
          >
            {isMarkingAll ? (
              <LoaderCircle className="animate-spin" />
            ) : (
              <CheckCheck />
            )}
          </Button>
        </div>
        {open && <NotificationDropdownList />}
        <Button asChild className="h-11 shrink-0 rounded-none font-semibold">
          <Link
            to={PATHS.roleNotifications(role)}
            onClick={() => setOpen(false)}
          >
            View All Notifications
          </Link>
        </Button>
      </PopoverContent>
    </Popover>
  );
}
