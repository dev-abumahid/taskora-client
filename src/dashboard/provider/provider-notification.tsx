import { MarkAllReadButton } from "@/components/notifications/mark-all-read-button";
import { NotificationList } from "@/components/notifications/notification-list";
import { RequireAuth } from "@/components/shared/require-auth";
import { useGetNotificationUnreadCountQuery } from "@/redux/apis/notification.api";

function ProviderNotifications() {
  const { data: unread = 0 } = useGetNotificationUnreadCountQuery();

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div className="flex items-center gap-2">
          <h1 className="text-2xl font-bold text-foreground">Notifications</h1>
          {unread > 0 && (
            <span className="rounded-full bg-primary px-2 py-0.5 text-xs font-semibold text-primary-foreground tabular-nums">
              {unread} unread
            </span>
          )}
        </div>
        <MarkAllReadButton />
      </div>
      <NotificationList />
    </div>
  );
}

/** The provider's notifications; tapping one marks it read. */
export default function ProviderNotificationPage() {
  return (
    <RequireAuth>
      <ProviderNotifications />
    </RequireAuth>
  );
}
