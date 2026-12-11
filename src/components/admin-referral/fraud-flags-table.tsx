import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { UserTableHead } from "@/components/admin-users/user-table-head";
import { Button } from "@/components/ui/button";
import { Table, TableBody, TableCell, TableRow } from "@/components/ui/table";
import { formatSnakeCase } from "@/lib/format";
import type { T_admin_fraud_flag } from "@/types/admin-referral";
import { Eye } from "lucide-react";
import { FlagUserCell } from "./flag-user-cell";
import { ruleLabel } from "./fraud-flag-options";
import { FraudFlagRowMenu } from "./fraud-flag-row-menu";
import { formatDateTime } from "./referral-date";
import { RiskBadge } from "./risk-badge";

const COLUMNS = [
  "Flagged User",
  "Matched User",
  "Rule / Detection",
  "Risk Level",
  "Status",
  "Flagged At",
  "Action",
];
const CELL = "px-4 py-3 2xl:px-6";

type FraudFlagsTableProps = {
  flags: T_admin_fraud_flag[];
  onInspect: (flag: T_admin_fraud_flag) => void;
  onReview: (flag: T_admin_fraud_flag) => void;
};

/** One row per fraud flag, with inspect and review actions. */
export function FraudFlagsTable({
  flags,
  onInspect,
  onReview,
}: FraudFlagsTableProps) {
  return (
    <Table className="min-w-260">
      <UserTableHead columns={COLUMNS} dense />
      <TableBody>
        {flags.map((flag) => (
          <TableRow key={flag.id}>
            <TableCell className={`${CELL} max-w-60`}>
              <FlagUserCell user={flag.user} fallback="Unknown User" />
            </TableCell>
            <TableCell className={`${CELL} max-w-60`}>
              <FlagUserCell user={flag.relatedUser} fallback="N/A" />
            </TableCell>
            <TableCell className={`${CELL} max-w-56`}>
              <p className="text-xs font-bold tracking-wide text-foreground">
                {ruleLabel(flag.rule)}
              </p>
              <p className="truncate text-xs text-muted-foreground">
                {flag.matchedFields.length
                  ? flag.matchedFields.map(formatSnakeCase).join(", ")
                  : "Identity Collision"}
              </p>
            </TableCell>
            <TableCell className={CELL}>
              <RiskBadge level={flag.riskLevel} />
            </TableCell>
            <TableCell className={CELL}>
              <UserStatusBadge status={flag.status} />
            </TableCell>
            <TableCell className={`${CELL} text-muted-foreground`}>
              {formatDateTime(flag.createdAt)}
            </TableCell>
            <TableCell className={CELL}>
              <div className="flex items-center gap-1">
                <Button
                  type="button"
                  variant="ghost"
                  size="icon-sm"
                  className="text-primary hover:bg-primary/10 hover:text-primary"
                  aria-label="View inspection details"
                  title="View inspection details"
                  onClick={() => onInspect(flag)}
                >
                  <Eye />
                </Button>
                <FraudFlagRowMenu
                  onInspect={() => onInspect(flag)}
                  onReview={() => onReview(flag)}
                />
              </div>
            </TableCell>
          </TableRow>
        ))}
      </TableBody>
    </Table>
  );
}
