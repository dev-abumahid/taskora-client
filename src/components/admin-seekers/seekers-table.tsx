import { UserRowActions } from "@/components/admin-users/user-row-actions";
import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { UserTableHead } from "@/components/admin-users/user-table-head";
import { Table, TableBody, TableCell, TableRow } from "@/components/ui/table";
import { formatDate } from "@/lib/format";
import type { T_admin_seeker } from "@/types/admin";

const COLUMNS = ["Name", "Email", "Status", "Total Jobs", "Joined", "Action"];
const CELL = "px-4 py-3 sm:px-6";

type SeekersTableProps = {
  seekers: T_admin_seeker[];
  onView: (seeker: T_admin_seeker) => void;
  onToggleStatus: (seeker: T_admin_seeker) => void;
};

/** Seekers with their status, job count and view / (de)activate actions. */
export function SeekersTable({
  seekers,
  onView,
  onToggleStatus,
}: SeekersTableProps) {
  return (
    <Table className="min-w-200">
      <UserTableHead columns={COLUMNS} />
      <TableBody>
        {seekers.map((seeker) => (
          <TableRow key={seeker.id}>
            <TableCell className={`${CELL} font-medium text-foreground`}>
              {seeker.name || "-"}
            </TableCell>
            <TableCell
              className={`${CELL} max-w-64 truncate text-muted-foreground`}
              title={seeker.email || undefined}
            >
              {seeker.email || "-"}
            </TableCell>
            <TableCell className={CELL}>
              <UserStatusBadge status={seeker.status} />
            </TableCell>
            <TableCell className={CELL}>{seeker.totalJobs}</TableCell>
            <TableCell className={`${CELL} text-muted-foreground`}>
              {formatDate(seeker.joinedAt)}
            </TableCell>
            <TableCell className={CELL}>
              <UserRowActions
                name={seeker.name || "seeker"}
                status={seeker.status}
                onView={() => onView(seeker)}
                onToggleStatus={() => onToggleStatus(seeker)}
              />
            </TableCell>
          </TableRow>
        ))}
      </TableBody>
    </Table>
  );
}
