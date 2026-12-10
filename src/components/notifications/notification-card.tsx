import type { T_notification } from "@/types/notification";
import { cn } from "cn";
import { formatNotificationAgo } from "./notification-format";
import { NotificationTypeIcon } from "./notification-type-icon";

type NotificationCardProps = {
  notification: T_notification;
  onOpen: (notification: T_notification) => void;
};

/** One notification; unread ones have a primary border and dot. */
export function NotificationCard({
  notification,
  onOpen,
}: NotificationCardProps) {
  const isUnread = !notification.readAt;
  const time = notification.createdAt ?? notification.sentAt;

  return (
    <button
      type="button"
      onClick={() => onOpen(notification)}
      className={cn(
        "flex w-full items-center gap-3 rounded-xl border bg-card p-4 text-left transition-colors hover:bg-muted/50 focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none sm:gap-4",
        isUnread && "border-primary",
      )}
    >
      <NotificationTypeIcon type={notification.type} />
      <span className="flex min-w-0 flex-1 flex-col gap-0.5">
        <span className="text-sm font-semibold text-foreground sm:text-base">
          {notification.title}
          {isUnread && <span className="sr-only"> (unread)</span>}
        </span>
        {notification.body && (
          <span className="line-clamp-2 text-sm text-muted-foreground">
            {notification.body}
          </span>
        )}
      </span>
      <span className="flex shrink-0 flex-col items-end gap-2 self-start">
        {time && (
          <time dateTime={time} className="text-xs text-muted-foreground">
            {formatNotificationAgo(time)}
          </time>
        )}
        {isUnread && (
          <span aria-hidden className="size-2 rounded-full bg-primary" />
        )}
      </span>
    </button>
  );
}
