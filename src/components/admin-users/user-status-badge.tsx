import { formatSnakeCase } from "@/lib/format";
import { cn } from "@/lib/utils";

const STYLES: Record<string, string> = {
  active: "border-success bg-success/10 text-success",
  inactive: "border-primary bg-accent text-primary",
  deleted: "border-destructive bg-destructive/10 text-destructive",
  suspended: "border-muted-foreground bg-muted text-muted-foreground",
  // Provider verification
  verified: "border-success bg-success/10 text-success",
  approved: "border-success bg-success/10 text-success",
  accepted: "border-success bg-success/10 text-success",
  submitted: "border-primary bg-accent text-primary",
  pending: "border-warning bg-warning/10 text-warning",
  in_review: "border-warning bg-warning/10 text-warning",
  rejected: "border-destructive bg-destructive/10 text-destructive",
  // Referrals
  registered: "border-primary bg-accent text-primary",
  qualified: "border-success bg-success/10 text-success",
  fraud_flagged: "border-destructive bg-destructive/10 text-destructive",
  // Rewards
  on_hold: "border-warning bg-warning/10 text-warning",
  available: "border-success bg-success/10 text-success",
  redeemed: "border-primary bg-accent text-primary",
  withdrawn: "border-primary bg-accent text-primary",
  reversed: "border-destructive bg-destructive/10 text-destructive",
  cancelled: "border-muted-foreground bg-muted text-muted-foreground",
  // Fraud flags
  open: "border-destructive bg-destructive/10 text-destructive",
  cleared: "border-success bg-success/10 text-success",
  confirmed: "border-destructive bg-destructive/10 text-destructive",
  // Reports
  processed: "border-success bg-success/10 text-success",
  resolved: "border-success bg-success/10 text-success",
  warned: "border-warning bg-warning/10 text-warning",
  warning_sent: "border-warning bg-warning/10 text-warning",
  dismissed: "border-muted-foreground bg-muted text-muted-foreground",
};

/** Account or verification status pill, e.g. Active, Inactive, Pending, Approved. */
export function UserStatusBadge({ status }: { status: string }) {
  return (
    <span
      className={cn(
        "inline-flex items-center rounded-lg border px-2 py-0.5 text-xs font-semibold",
        STYLES[status.toLowerCase()] ??
          "border-muted-foreground bg-muted text-muted-foreground",
      )}
    >
      {formatSnakeCase(status) || "Unknown"}
    </span>
  );
}
