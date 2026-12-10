import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { formatDate } from "@/lib/format";
import type { T_provider_report_item } from "@/types/report";
import { cn } from "cn";
import { REPORT_REASON_LABELS } from "./report-constants";

const COLUMNS = ["User", "Reason", "Description", "Status", "Submitted"];

const STATUS_STYLES: Record<
  T_provider_report_item["status"],
  { label: string; className: string }
> = {
  pending: {
    label: "Pending",
    className: "border-warning bg-warning/10 text-warning",
  },
  reviewed: {
    label: "Under Review",
    className: "border-primary bg-accent text-primary",
  },
  resolved: {
    label: "Resolved",
    className: "border-success bg-success/10 text-success",
  },
};

/** Responsive table showing submitted provider reports. */
export function ReportTable({
  reports,
}: {
  reports: T_provider_report_item[];
}) {
  if (reports.length === 0) {
    return (
      <div className="flex min-h-48 items-center justify-center rounded-xl border bg-card p-8 text-sm text-muted-foreground">
        No reports submitted yet.
      </div>
    );
  }

  return (
    <div className="overflow-hidden rounded-xl border bg-card shadow-xs">
      <Table className="min-w-180">
        <TableHeader>
          <TableRow className="bg-muted/50 hover:bg-muted/50">
            {COLUMNS.map((column) => (
              <TableHead
                key={column}
                className="px-6 py-4 text-xs font-semibold text-muted-foreground sm:text-sm"
              >
                {column}
              </TableHead>
            ))}
          </TableRow>
        </TableHeader>
        <TableBody>
          {reports.map((report) => {
            const status = STATUS_STYLES[report.status];
            return (
              <TableRow key={report.id}>
                <TableCell className="px-6 py-4 font-medium text-foreground">
                  {report.subjectUserName}
                </TableCell>
                <TableCell className="px-6 py-4">
                  <span className="inline-flex items-center rounded-md bg-muted px-2.5 py-0.5 text-xs font-medium text-foreground">
                    {REPORT_REASON_LABELS[report.reportKind]}
                  </span>
                </TableCell>
                <TableCell className="max-w-md px-6 py-4 text-sm text-muted-foreground">
                  <p className="line-clamp-2">{report.description}</p>
                </TableCell>
                <TableCell className="px-6 py-4">
                  <span
                    className={cn(
                      "inline-flex items-center rounded-lg border px-2 py-0.5 text-xs font-semibold",
                      status.className,
                    )}
                  >
                    {status.label}
                  </span>
                </TableCell>
                <TableCell className="px-6 py-4 text-sm text-muted-foreground">
                  {formatDate(report.createdAt)}
                </TableCell>
              </TableRow>
            );
          })}
        </TableBody>
      </Table>
    </div>
  );
}
