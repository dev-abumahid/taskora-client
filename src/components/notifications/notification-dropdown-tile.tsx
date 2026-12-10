import type { T_notification } from "@/types/notification";
import { cn } from "cn";
import { formatNotificationAgo } from "./notification-format";
import { NotificationTypeIcon } from "./notification-type-icon";

type NotificationDropdownTileProps = {
  notification: T_notification;
  onOpen: (notification: T_notification) => void;
};

/** One notification in the bell dropdown; unread ones are highlighted. */
export function NotificationDropdownTile({
  notification,
  onOpen,
}: NotificationDropdownTileProps) {
  const isUnread = !notification.readAt;
  const time = notification.createdAt ?? notification.sentAt;

  return (
    <button
      type="button"
      onClick={() => onOpen(notification)}
      className={cn(
        "flex w-full items-start gap-3 px-4 py-3 text-left transition-colors hover:bg-muted/60 focus-visible:bg-muted/60 focus-visible:outline-none",
        isUnread && "bg-accent/60",
      )}
    >
      <NotificationTypeIcon type={notification.type} className="size-9" />
      <span className="flex min-w-0 flex-1 flex-col gap-0.5">
        <span className="text-sm font-semibold text-foreground">
          {notification.title}
          {isUnread && <span className="sr-only"> (unread)</span>}
        </span>
        {notification.body && (
          <span className="line-clamp-2 text-xs text-muted-foreground">
            {notification.body}
          </span>
        )}
        {time && (
          <time dateTime={time} className="text-[0.7rem] text-muted-foreground">
            {formatNotificationAgo(time)}
          </time>
        )}
      </span>
      {isUnread && (
        <span
          aria-hidden
          className="mt-1.5 size-2 shrink-0 rounded-full bg-primary"
        />
      )}
    </button>
  );
}
