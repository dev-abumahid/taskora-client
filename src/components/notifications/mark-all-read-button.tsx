import { Button } from "@/components/ui/button";
import { getApiErrorMessage } from "@/lib/api-error";
import { useMarkAllNotificationsReadMutation } from "@/redux/apis/notification.api";
import { CheckCheck, LoaderCircle } from "lucide-react";

export function MarkAllReadButton() {
  const [markAllRead, { isLoading, error }] =
    useMarkAllNotificationsReadMutation();

  return (
    <div className="flex flex-col items-end gap-1">
      <Button
        variant="outline"
        size="sm"
        onClick={() => void markAllRead()}
        disabled={isLoading}
      >
        {isLoading ? <LoaderCircle className="animate-spin" /> : <CheckCheck />}
        Mark all as read
      </Button>
      {error && (
        <p role="alert" className="text-xs text-destructive">
          {getApiErrorMessage(error, "Something went wrong")}
        </p>
      )}
    </div>
  );
}
