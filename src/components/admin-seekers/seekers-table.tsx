import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { Button } from "@/components/ui/button";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { formatDate } from "@/lib/format";
import type { T_admin_seeker } from "@/types/admin";
import { Eye, UserCheck, UserX } from "lucide-react";

const COLUMNS = ["Name", "Email", "Status", "Total Jobs", "Joined", "Action"];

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
      <TableHeader>
        <TableRow className="bg-muted/50 hover:bg-muted/50">
          {COLUMNS.map((column) => (
            <TableHead
              key={column}
              className="px-4 py-3 text-xs font-semibold text-muted-foreground sm:px-6 sm:text-sm"
            >
              {column}
            </TableHead>
          ))}
        </TableRow>
      </TableHeader>
      <TableBody>
        {seekers.map((seeker) => (
          <SeekerRow
            key={seeker.id}
            seeker={seeker}
            onView={onView}
            onToggleStatus={onToggleStatus}
          />
        ))}
      </TableBody>
    </Table>
  );
}

type SeekerRowProps = {
  seeker: T_admin_seeker;
  onView: (seeker: T_admin_seeker) => void;
  onToggleStatus: (seeker: T_admin_seeker) => void;
};

function SeekerRow({ seeker, onView, onToggleStatus }: SeekerRowProps) {
  const name = seeker.name || "-";
  const isActive = seeker.status === "active";
  const canToggle = isActive || seeker.status === "inactive";

  return (
    <TableRow>
      <TableCell className="px-4 py-3 font-medium text-foreground sm:px-6">
        {name}
      </TableCell>
      <TableCell className="px-4 py-3 text-muted-foreground sm:px-6">
        {seeker.email || "-"}
      </TableCell>
      <TableCell className="px-4 py-3 sm:px-6">
        <UserStatusBadge status={seeker.status} />
      </TableCell>
      <TableCell className="px-4 py-3 sm:px-6">{seeker.totalJobs}</TableCell>
      <TableCell className="px-4 py-3 text-muted-foreground sm:px-6">
        {formatDate(seeker.joinedAt)}
      </TableCell>
      <TableCell className="px-4 py-3 sm:px-6">
        <div className="flex items-center gap-1">
          <Button
            type="button"
            variant="ghost"
            size="icon-sm"
            aria-label={`View ${name}`}
            onClick={() => onView(seeker)}
          >
            <Eye />
          </Button>
          {canToggle && (
            <Button
              type="button"
              variant="ghost"
              size="icon-sm"
              aria-label={`${isActive ? "Deactivate" : "Reactivate"} ${name}`}
              className={
                isActive
                  ? "text-destructive hover:bg-destructive/10 hover:text-destructive"
                  : "text-success hover:bg-success/10 hover:text-success"
              }
              onClick={() => onToggleStatus(seeker)}
            >
              {isActive ? <UserX /> : <UserCheck />}
            </Button>
          )}
        </div>
      </TableCell>
    </TableRow>
  );
}
