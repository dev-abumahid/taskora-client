import { Skeleton } from "@/components/ui/skeleton";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useGetNotificationSettingsQuery,
  useUpdateNotificationSettingsMutation,
} from "@/redux/apis/provider-settings.api";
import { cn } from "cn";
import { Bell, MessageSquare } from "lucide-react";
import { useState, type ReactNode } from "react";
import { SettingsAlert } from "./settings-card";

/** Two-column Notification Preferences tab. */
export function NotificationsTab({
  singleColumn = false,
}: {
  singleColumn?: boolean;
}) {
  const { data: settings, isLoading } = useGetNotificationSettingsQuery();
  const [updateSettings, { isLoading: isUpdating }] =
    useUpdateNotificationSettingsMutation();
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const toggle = async (
    key: "pushEnabled" | "messageAlertsEnabled",
    next: boolean,
  ) => {
    setErrorMsg(null);
    try {
      await updateSettings({
        emailEnabled: settings?.emailEnabled ?? false,
        pushEnabled:
          key === "pushEnabled" ? next : (settings?.pushEnabled ?? false),
        messageAlertsEnabled:
          key === "messageAlertsEnabled"
            ? next
            : (settings?.messageAlertsEnabled ?? false),
      }).unwrap();
    } catch (error) {
      setErrorMsg(
        getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to update notification preferences.",
        ),
      );
    }
  };

  if (isLoading) {
    return (
      <div className={cn("grid grid-cols-1 gap-6", !singleColumn && "lg:grid-cols-2")} aria-busy="true">
        <Skeleton className="h-28 rounded-xl" />
        <Skeleton className="h-28 rounded-xl" />
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-4">
      {errorMsg && <SettingsAlert type="error" message={errorMsg} />}

      <div className={cn("grid grid-cols-1 gap-6", !singleColumn && "lg:grid-cols-2")}>
        <NotificationToggleCard
          icon={<Bell className="size-5 text-primary" aria-hidden />}
          title="Push Notifications"
          description="Get real-time notifications in your browser"
          checked={settings?.pushEnabled ?? false}
          disabled={isUpdating}
          onChange={(val) => void toggle("pushEnabled", val)}
        />

        <NotificationToggleCard
          icon={<MessageSquare className="size-5 text-primary" aria-hidden />}
          title="Message Alerts"
          description="Get notified when you receive new messages"
          checked={settings?.messageAlertsEnabled ?? false}
          disabled={isUpdating}
          onChange={(val) => void toggle("messageAlertsEnabled", val)}
        />
      </div>
    </div>
  );
}

function NotificationToggleCard({
  icon,
  title,
  description,
  checked,
  disabled,
  onChange,
}: {
  icon: ReactNode;
  title: string;
  description: string;
  checked: boolean;
  disabled: boolean;
  onChange: (next: boolean) => void;
}) {
  return (
    <div className="flex items-center justify-between gap-4 rounded-xl border bg-card p-5 shadow-xs">
      <div className="flex items-start gap-3">
        <div className="rounded-lg border bg-accent p-2.5">{icon}</div>
        <div className="space-y-0.5">
          <h3 className="text-sm font-semibold text-foreground">{title}</h3>
          <p className="text-xs text-muted-foreground">{description}</p>
        </div>
      </div>

      <button
        type="button"
        role="switch"
        aria-checked={checked}
        aria-label={title}
        disabled={disabled}
        onClick={() => onChange(!checked)}
        className={cn(
          "relative inline-flex h-6 w-11 shrink-0 cursor-pointer items-center rounded-full border-2 border-transparent transition-colors focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-none disabled:cursor-not-allowed disabled:opacity-50",
          checked ? "bg-primary" : "bg-muted",
        )}
      >
        <span
          className={cn(
            "pointer-events-none block size-5 rounded-full bg-background shadow-sm transition-transform",
            checked ? "translate-x-5" : "translate-x-0",
          )}
        />
      </button>
    </div>
  );
}
