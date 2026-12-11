import { UserRowActions } from "@/components/admin-users/user-row-actions";
import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { UserTableHead } from "@/components/admin-users/user-table-head";
import { Table, TableBody, TableCell, TableRow } from "@/components/ui/table";
import { formatDate, formatMoney } from "@/lib/format";
import type { T_admin_provider } from "@/types/admin";
import { ProviderRating } from "./provider-rating";

const COLUMNS = [
  "Name",
  "Category",
  "Rating",
  "Status",
  "Joined",
  "Earnings",
  "Verification",
  "Action",
];
const CELL = "px-4 py-3 2xl:px-6";

type ProvidersTableProps = {
  providers: T_admin_provider[];
  onView: (provider: T_admin_provider) => void;
  onToggleStatus: (provider: T_admin_provider) => void;
};

/** Providers with rating, earnings, verification and view / (de)activate. */
export function ProvidersTable({
  providers,
  onView,
  onToggleStatus,
}: ProvidersTableProps) {
  return (
    <Table className="min-w-240">
      <UserTableHead columns={COLUMNS} dense />
      <TableBody>
        {providers.map((provider) => (
          <TableRow key={provider.id}>
            <TableCell className={`${CELL} font-medium text-foreground`}>
              {provider.name || "-"}
            </TableCell>
            <TableCell
              className={`${CELL} max-w-48 truncate text-muted-foreground`}
              title={provider.category || undefined}
            >
              {provider.category || "-"}
            </TableCell>
            <TableCell className={CELL}>
              <ProviderRating rating={provider.rating} />
            </TableCell>
            <TableCell className={CELL}>
              <UserStatusBadge status={provider.status} />
            </TableCell>
            <TableCell className={`${CELL} text-muted-foreground`}>
              {formatDate(provider.joinedAt)}
            </TableCell>
            <TableCell className={CELL}>
              {formatMoney(provider.totalEarnings, provider.currency)}
            </TableCell>
            <TableCell className={CELL}>
              <UserStatusBadge status={provider.verificationStatus} />
            </TableCell>
            <TableCell className={CELL}>
              <UserRowActions
                name={provider.name || "provider"}
                status={provider.status}
                onView={() => onView(provider)}
                onToggleStatus={() => onToggleStatus(provider)}
              />
            </TableCell>
          </TableRow>
        ))}
      </TableBody>
    </Table>
  );
}
