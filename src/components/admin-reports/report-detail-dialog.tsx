import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { QueryState } from "@/components/shared/query-state";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Skeleton } from "@/components/ui/skeleton";
import { formatDate, formatSnakeCase } from "@/lib/format";
import { useGetAdminReportQuery } from "@/redux/apis/admin-report.api";
import type { T_report_action, T_report_user } from "@/types/admin-report";
import { Ban, Send, X } from "lucide-react";
import { useState } from "react";
import { ReportActionDialog } from "./report-action-dialog";
import { ReportDetailField } from "./report-detail-field";
import { ReportOutcome } from "./report-outcome";

type ReportDetailDialogProps = {
  reportId: string | null;
  onClose: () => void;
};

function UserValue({ user }: { user: T_report_user }) {
  return (
    <>
      <span className="font-medium">{user.name}</span>
      {user.role && (
        <span className="ml-1.5 text-muted-foreground">
          [{formatSnakeCase(user.role)}]
        </span>
      )}
      {user.email && user.email !== user.name && (
        <span className="block text-xs text-muted-foreground">
          {user.email}
        </span>
      )}
    </>
  );
}

/** Report details; a pending report can be rejected, warned or suspended. */
export function ReportDetailDialog({
  reportId,
  onClose,
}: ReportDetailDialogProps) {
  const { data, isFetching, isError, refetch } = useGetAdminReportQuery(
    reportId ?? "",
    { skip: !reportId, refetchOnMountOrArgChange: true },
  );
  const report = data?.id === reportId ? data : undefined;
  const [action, setAction] = useState<T_report_action | null>(null);

  return (
    <>
      <Dialog
        open={reportId !== null}
        onOpenChange={(open) => !open && onClose()}
      >
        <DialogContent className="max-h-[90dvh] overflow-y-auto sm:max-w-2xl">
          <DialogHeader>
            <DialogTitle>Report Details</DialogTitle>
          </DialogHeader>
          <QueryState
            isLoading={!report && !isError}
            isError={isError && !report}
            isEmpty={!report}
            onRetry={refetch}
            loading={
              <div className="grid gap-3 sm:grid-cols-2" aria-busy="true">
                {Array.from({ length: 6 }, (_, index) => (
                  <Skeleton key={index} className="h-16 rounded-lg" />
                ))}
              </div>
            }
            errorMessage="We couldn't load this report."
            emptyMessage="Report not found."
          >
            {report && (
              <div
                className="space-y-4 transition-opacity"
                aria-busy={isFetching}
              >
                <ReportOutcome report={report} />
                <dl className="grid gap-3 sm:grid-cols-2">
                  <ReportDetailField label="Reporter">
                    <UserValue user={report.reporter} />
                  </ReportDetailField>
                  <ReportDetailField label="Reported User">
                    <UserValue user={report.subjectUser} />
                  </ReportDetailField>
                  <ReportDetailField label="Report ID">
                    <span className="font-mono text-xs">
                      {report.reportRef}
                    </span>
                  </ReportDetailField>
                  <ReportDetailField label="Status">
                    <UserStatusBadge status={report.status} />
                  </ReportDetailField>
                  <ReportDetailField label="Reason for Report">
                    {formatSnakeCase(report.reportKind) || "-"}
                  </ReportDetailField>
                  <ReportDetailField label="Reported on">
                    {report.createdAt ? formatDate(report.createdAt) : "-"}
                  </ReportDetailField>
                  <ReportDetailField
                    label="Description"
                    className="sm:col-span-2"
                  >
                    <span className="whitespace-pre-line">
                      {report.description || "-"}
                    </span>
                  </ReportDetailField>
                </dl>

                {report.status === "pending" && (
                  <div className="grid gap-2 sm:grid-cols-3">
                    <Button
                      type="button"
                      variant="outline"
                      className="border-destructive/40 text-destructive hover:bg-destructive/10 hover:text-destructive"
                      onClick={() => setAction("dismiss")}
                    >
                      <X aria-hidden />
                      Reject Report
                    </Button>
                    <Button type="button" onClick={() => setAction("warn")}>
                      <Send aria-hidden />
                      Send Warning
                    </Button>
                    <Button
                      type="button"
                      variant="destructive"
                      onClick={() => setAction("suspend")}
                    >
                      <Ban aria-hidden />
                      Suspend User
                    </Button>
                  </div>
                )}
              </div>
            )}
          </QueryState>
        </DialogContent>
      </Dialog>

      {reportId && (
        <ReportActionDialog
          reportId={reportId}
          action={action}
          onClose={() => setAction(null)}
          onDone={() => {
            setAction(null);
            onClose();
          }}
        />
      )}
    </>
  );
}
