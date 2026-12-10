import { formatSnakeCase } from "@/lib/format";
import { cn } from "@/lib/utils";

const STYLES: Record<string, string> = {
  active: "border-success bg-success/10 text-success",
  inactive: "border-primary bg-accent text-primary",
  deleted: "border-destructive bg-destructive/10 text-destructive",
  suspended: "border-muted-foreground bg-muted text-muted-foreground",
};

/** Account status pill: Active, Inactive, Deleted, Suspended. */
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
