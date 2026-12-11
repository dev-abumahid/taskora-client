import { CopyIdButton } from "@/components/admin-shared/copy-id-button";
import { shortId } from "@/components/admin-shared/short-id";
import { UserTableHead } from "@/components/admin-users/user-table-head";
import { Table, TableBody, TableCell, TableRow } from "@/components/ui/table";
import { formatDate, formatMoney, formatSnakeCase } from "@/lib/format";
import type { T_admin_payment } from "@/types/admin";

const COLUMNS = ["ID", "Sender", "Type", "Date", "Amount"];
const CELL = "px-4 py-3 sm:px-6";

/** Transaction history rows. */
export function PaymentsTable({ payments }: { payments: T_admin_payment[] }) {
  return (
    <Table className="min-w-180">
      <UserTableHead columns={COLUMNS} />
      <TableBody>
        {payments.map((payment) => (
          <TableRow key={payment.transactionId}>
            <TableCell className={CELL}>
              <div className="flex items-center gap-1">
                <span
                  className="font-mono text-xs text-foreground"
                  title={payment.transactionId}
                >
                  #{shortId(payment.transactionId)}
                </span>
                <CopyIdButton
                  id={payment.transactionId}
                  label="Copy transaction ID"
                />
              </div>
            </TableCell>
            <TableCell className={CELL}>
              <p className="font-medium text-foreground">
                {payment.senderName}
              </p>
              {payment.senderEmail && (
                <p className="text-xs text-muted-foreground">
                  {payment.senderEmail}
                </p>
              )}
            </TableCell>
            <TableCell className={CELL}>
              {formatSnakeCase(payment.type)}
            </TableCell>
            <TableCell className={`${CELL} text-muted-foreground`}>
              {formatDate(payment.date)}
            </TableCell>
            <TableCell className={`${CELL} font-semibold text-foreground`}>
              {formatMoney(payment.amount, payment.currency)}
            </TableCell>
          </TableRow>
        ))}
      </TableBody>
    </Table>
  );
}
