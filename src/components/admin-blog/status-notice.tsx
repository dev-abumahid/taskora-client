import { Button } from "@/components/ui/button";
import { CheckCircle2, X } from "lucide-react";

/** A dismissible success message, announced to screen readers. */
export function StatusNotice({
  message,
  onDismiss,
}: {
  message: string | null;
  onDismiss: () => void;
}) {
  return (
    <div aria-live="polite">
      {message && (
        <div className="flex items-center gap-2 rounded-lg border border-success/30 bg-success/10 px-3 py-2 text-sm text-success">
          <CheckCircle2 className="size-4 shrink-0" aria-hidden />
          <p className="flex-1">{message}</p>
          <Button
            type="button"
            variant="ghost"
            size="icon-xs"
            aria-label="Dismiss"
            className="text-success hover:bg-success/10 hover:text-success"
            onClick={onDismiss}
          >
            <X />
          </Button>
        </div>
      )}
    </div>
  );
}
