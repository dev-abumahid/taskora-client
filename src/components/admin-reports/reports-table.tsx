import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { UserTableHead } from "@/components/admin-users/user-table-head";
import { Button } from "@/components/ui/button";
import { Table, TableBody, TableCell, TableRow } from "@/components/ui/table";
import { formatDate, formatSnakeCase } from "@/lib/format";
import type { T_admin_report } from "@/types/admin-report";
import { Eye } from "lucide-react";
import { ExportWarningChatButton } from "./export-warning-chat-button";

const CELL = "px-4 py-3 sm:px-6";

type ReportsTableProps = {
  reports: T_admin_report[];
  /** Processed reports also offer their warning chat as a PDF. */
  showChatHistory: boolean;
  onView: (report: T_admin_report) => void;
};

/** Report rows: id, people, reason, date, status and actions. */
export function ReportsTable({
  reports,
  showChatHistory,
  onView,
}: ReportsTableProps) {
  const columns = [
    "ID",
    "Reporter",
    "Reported User",
    "Reason",
    "Date",
    "Status",
    "View",
    ...(showChatHistory ? ["Chat History"] : []),
  ];

  return (
    <Table className="min-w-220">
      <UserTableHead columns={columns} />
      <TableBody>
        {reports.map((report) => (
          <TableRow key={report.id}>
            <TableCell className={`${CELL} font-mono text-xs`}>
              {report.reportRef}
            </TableCell>
            <TableCell className={`${CELL} font-medium text-foreground`}>
              {report.reporter.name}
            </TableCell>
            <TableCell className={`${CELL} font-medium text-foreground`}>
              {report.subjectUser.name}
            </TableCell>
            <TableCell className={CELL}>
              {formatSnakeCase(report.reportKind) || "-"}
            </TableCell>
            <TableCell className={`${CELL} text-muted-foreground`}>
              {report.createdAt ? formatDate(report.createdAt) : "-"}
            </TableCell>
            <TableCell className={CELL}>
              <UserStatusBadge status={report.status} />
            </TableCell>
            <TableCell className={CELL}>
              <Button
                type="button"
                variant="ghost"
                size="icon-sm"
                aria-label={`View report ${report.reportRef}`}
                onClick={() => onView(report)}
              >
                <Eye />
              </Button>
            </TableCell>
            {showChatHistory && (
              <TableCell className={CELL}>
                {report.warningThreadId ? (
                  <ExportWarningChatButton threadId={report.warningThreadId} />
                ) : (
                  <span className="text-muted-foreground">-</span>
                )}
              </TableCell>
            )}
          </TableRow>
        ))}
      </TableBody>
    </Table>
  );
}
