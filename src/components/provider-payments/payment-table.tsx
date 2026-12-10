import { JobStatusBadge } from "@/components/provider-jobs/job-status-badge";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { formatCurrency, formatDate } from "@/lib/format";
import type { T_payment, T_payment_status } from "@/types/payment";
import { PaymentInvoiceActions, PaymentJobLink } from "./payment-actions";

type PaymentTableProps = {
  payments: T_payment[];
  status: T_payment_status;
};

/** Columns per tab, as in Flutter: Refunded has no Status column. */
function columnsFor(status: T_payment_status) {
  const last =
    status === "paid"
      ? "Invoice"
      : status === "refunded"
        ? "Details"
        : "Task Details";
  return [
    "ID",
    "Title",
    "Client",
    "Date",
    "Amount",
    ...(status === "refunded" ? [] : ["Status"]),
    last,
  ];
}

const shortId = (id: string) => `#${id.slice(0, 4).toUpperCase()}`;

/** A bad date from the server shows "N/A" instead of breaking the table. */
const isValidDate = (iso: string) => !Number.isNaN(new Date(iso).getTime());

/** Scrolls sideways inside its card on narrow screens. */
export function PaymentTable({ payments, status }: PaymentTableProps) {
  const columns = columnsFor(status);

  return (
    <Table className="min-w-200">
      <TableHeader>
        <TableRow className="bg-muted/50 hover:bg-muted/50">
          {columns.map((column) => (
            <TableHead
              key={column}
              className="px-5 py-3.5 text-xs font-semibold text-muted-foreground sm:text-sm"
            >
              {column}
            </TableHead>
          ))}
        </TableRow>
      </TableHeader>
      <TableBody>
        {payments.map((payment) => (
          <TableRow key={payment.id}>
            <TableCell
              className="px-5 py-3.5 font-medium text-muted-foreground"
              title={payment.id}
            >
              {shortId(payment.id)}
            </TableCell>
            <TableCell
              className="max-w-56 truncate px-5 py-3.5 font-medium"
              title={payment.jobTitle}
            >
              {payment.jobTitle || "N/A"}
            </TableCell>
            <TableCell className="px-5 py-3.5">
              {payment.clientName || "N/A"}
            </TableCell>
            <TableCell className="px-5 py-3.5 whitespace-nowrap">
              {isValidDate(payment.createdAt) ? (
                <time dateTime={payment.createdAt}>
                  {formatDate(payment.createdAt)}
                </time>
              ) : (
                "N/A"
              )}
            </TableCell>
            <TableCell className="px-5 py-3.5 font-semibold tabular-nums">
              {formatCurrency(payment.amount, payment.currency)}
            </TableCell>
            {status !== "refunded" && (
              <TableCell className="px-5 py-3.5">
                <JobStatusBadge status={payment.status.toLowerCase()} />
              </TableCell>
            )}
            <TableCell className="px-5 py-3.5">
              {status === "paid" ? (
                <PaymentInvoiceActions invoiceUrl={payment.invoiceUrl} />
              ) : (
                <PaymentJobLink
                  jobId={payment.jobId}
                  jobTitle={payment.jobTitle}
                />
              )}
            </TableCell>
          </TableRow>
        ))}
      </TableBody>
    </Table>
  );
}
