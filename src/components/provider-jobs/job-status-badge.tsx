import { cn } from "cn";

const WAITING = "border-brand-orange/40 bg-brand-orange/10 text-brand-orange";
const ACTIVE = "border-warning bg-warning/10 text-warning";
const DONE = "border-success bg-success/10 text-success";
const STOPPED = "border-destructive bg-destructive/10 text-destructive";

/** Label and colours per job / bid status (statusWidget in Flutter). */
const STATUS_STYLES: Record<string, { label: string; className: string }> = {
  posted: {
    label: "Posted",
    className: "border-primary bg-accent text-primary",
  },
  requested: {
    label: "Requested",
    className: "border-primary bg-accent text-primary",
  },
  bidding: { label: "Bidding", className: WAITING },
  submitted: { label: "Bidding", className: WAITING },
  accepted: { label: "Accepted", className: DONE },
  declined: { label: "Declined", className: STOPPED },
  to_do: { label: "To Do", className: "border-primary bg-accent text-primary" },
  in_progress: { label: "In Progress", className: ACTIVE },
  inprogress: { label: "In Progress", className: ACTIVE },
  pending: { label: "Pending", className: ACTIVE },
  not_paid: { label: "Not Paid", className: WAITING },
  succeeded: { label: "Succeeded", className: DONE },
  paid: { label: "Paid", className: "border-primary bg-accent text-primary" },
  refunded: { label: "Refunded", className: STOPPED },
  completed: { label: "Completed", className: DONE },
  cancelled: {
    label: "Cancelled",
    className: "border-muted-foreground/40 bg-muted text-muted-foreground",
  },
};

type JobStatusBadgeProps = {
  status: string;
};

export function JobStatusBadge({ status }: JobStatusBadgeProps) {
  const style = STATUS_STYLES[status] ?? {
    label: status
      ? status.replaceAll("_", " ").replace(/^\w/, (c) => c.toUpperCase())
      : "Unknown",
    className: "border-border bg-muted text-foreground",
  };
  return (
    <span
      className={cn(
        "inline-flex shrink-0 items-center rounded-full border px-3 py-0.5 text-xs font-semibold w-fit",
        style.className,
      )}
    >
      {style.label}
    </span>
  );
}
