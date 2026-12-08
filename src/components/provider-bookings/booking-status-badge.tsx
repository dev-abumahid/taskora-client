import { cn } from "cn";

const LABELS: Record<string, string> = {
  posted: "Posted",
  bidding: "Bidding",
  selected: "Selected",
  pending: "Pending",
  processed: "Processed",
  completed: "Completed",
  cancelled: "Cancelled",
  rejected: "Rejected",
};

const WAITING = "border-warning bg-warning/10 text-warning";
const STYLES: Record<string, string> = {
  pending: WAITING,
  posted: WAITING,
  bidding: WAITING,
  selected: WAITING,
  processed: "border-primary bg-accent text-primary",
  in_progress: "border-primary bg-accent text-primary",
  completed: "border-success bg-success/10 text-success",
  rejected: "border-destructive bg-destructive/10 text-destructive",
  cancelled: "border-destructive bg-destructive/10 text-destructive",
};

type BookingStatusBadgeProps = {
  status: string;
};

/** Status pill, same colours as the Flutter web bookings table. */
export function BookingStatusBadge({ status }: BookingStatusBadgeProps) {
  const label = LABELS[status] ?? status.replaceAll("_", " ").toUpperCase();
  return (
    <span
      className={cn(
        "inline-flex items-center rounded-lg border px-2 py-0.5 text-xs font-semibold",
        STYLES[status] ??
          "border-muted-foreground bg-muted text-muted-foreground",
      )}
    >
      {label}
    </span>
  );
}
