import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { UserTableHead } from "@/components/admin-users/user-table-head";
import { Button } from "@/components/ui/button";
import { Table, TableBody, TableCell, TableRow } from "@/components/ui/table";
import type { T_admin_referral } from "@/types/admin-referral";
import { Eye } from "lucide-react";
import { formatDateTime } from "./referral-date";
import { ReferralPartyCell } from "./referral-party-cell";

const COLUMNS = [
  "Referrer (Inviter)",
  "Referred (Invitee)",
  "Code / Channel",
  "Status",
  "Registered At",
  "Action",
];
const CELL = "px-4 py-3 2xl:px-6";

type ReferralsTableProps = {
  referrals: T_admin_referral[];
  onView: (referral: T_admin_referral) => void;
};

/** One row per referral connection. */
export function ReferralsTable({ referrals, onView }: ReferralsTableProps) {
  return (
    <Table className="min-w-240">
      <UserTableHead columns={COLUMNS} dense />
      <TableBody>
        {referrals.map((referral) => (
          <TableRow key={referral.id}>
            <TableCell className={`${CELL} max-w-60`}>
              <ReferralPartyCell
                party={referral.referrer}
                role={referral.referrerRole}
                fallback="Unknown Referrer"
              />
            </TableCell>
            <TableCell className={`${CELL} max-w-60`}>
              <ReferralPartyCell
                party={referral.referred}
                role={referral.referredRole}
                fallback="Unknown User"
              />
            </TableCell>
            <TableCell className={CELL}>
              <p className="font-mono text-xs font-semibold text-foreground">
                {referral.referralCode || "-"}
              </p>
              <p className="text-[0.65rem] font-semibold tracking-wide text-muted-foreground uppercase">
                {referral.source}
              </p>
            </TableCell>
            <TableCell className={CELL}>
              <UserStatusBadge status={referral.status} />
            </TableCell>
            <TableCell className={`${CELL} text-muted-foreground`}>
              {formatDateTime(referral.registeredAt ?? referral.createdAt)}
            </TableCell>
            <TableCell className={CELL}>
              <Button
                type="button"
                variant="ghost"
                size="icon-sm"
                className="text-primary hover:bg-primary/10 hover:text-primary"
                aria-label="View connection details"
                title="View connection details"
                onClick={() => onView(referral)}
              >
                <Eye />
              </Button>
            </TableCell>
          </TableRow>
        ))}
      </TableBody>
    </Table>
  );
}
