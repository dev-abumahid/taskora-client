import { formatDate } from "@/lib/format";
import type { T_admin_report_detail } from "@/types/admin-report";
import { Ban, CircleX, TriangleAlert } from "lucide-react";

/** What was decided: warning sent, rejected (with reason) or suspended. */
export function ReportOutcome({ report }: { report: T_admin_report_detail }) {
  if (report.actionTaken === "warning_sent" || report.warningMessage) {
    return (
      <div className="flex gap-2 rounded-lg border border-warning/40 bg-warning/10 p-3 text-sm text-warning">
        <TriangleAlert className="mt-0.5 size-4 shrink-0" aria-hidden />
        <div className="space-y-1">
          <p className="font-semibold">
            Warning has been sent
            {report.warnedAt && ` on ${formatDate(report.warnedAt)}`}.
          </p>
          {report.warningMessage && (
            <p className="text-foreground">{report.warningMessage}</p>
          )}
        </div>
      </div>
    );
  }
  if (report.actionTaken === "dismissed" || report.dismissedReason) {
    return (
      <div className="flex gap-2 rounded-lg border border-destructive/30 bg-destructive/10 p-3 text-sm text-destructive">
        <CircleX className="mt-0.5 size-4 shrink-0" aria-hidden />
        <div className="space-y-1">
          <p className="font-semibold">Rejected</p>
          {report.dismissedReason && (
            <p className="text-foreground">
              <span className="text-muted-foreground">
                Reason for rejection:{" "}
              </span>
              {report.dismissedReason}
            </p>
          )}
        </div>
      </div>
    );
  }
  if (report.suspensionDeadline || report.actionTaken === "suspended") {
    return (
      <div className="flex gap-2 rounded-lg border bg-muted p-3 text-sm text-foreground">
        <Ban className="mt-0.5 size-4 shrink-0" aria-hidden />
        <p className="font-semibold">
          User suspended
          {report.suspensionDeadline &&
            ` until ${formatDate(report.suspensionDeadline)}`}
          .
        </p>
      </div>
    );
  }
  return null;
}
