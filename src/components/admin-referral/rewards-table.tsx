import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { UserTableHead } from "@/components/admin-users/user-table-head";
import { Button } from "@/components/ui/button";
import { Table, TableBody, TableCell, TableRow } from "@/components/ui/table";
import { formatMoney } from "@/lib/format";
import type { T_admin_reward, T_reward_action } from "@/types/admin-referral";
import { Eye } from "lucide-react";
import { formatDay } from "./referral-date";
import { RewardRowMenu } from "./reward-row-menu";
import { rewardTypeLabel } from "./reward-options";
import { RolePill } from "./role-pill";

const COLUMNS = [
  "Recipient",
  "Program & Type",
  "Amount",
  "Vesting / Hold",
  "Status",
  "Created At",
  "Action",
];
const CELL = "px-4 py-3 2xl:px-6";

type RewardsTableProps = {
  rewards: T_admin_reward[];
  onView: (reward: T_admin_reward) => void;
  onAction: (reward: T_admin_reward, action: T_reward_action) => void;
  onAdjustWallet: (reward: T_admin_reward) => void;
};

/** One row per reward, with its view button and actions menu. */
export function RewardsTable({
  rewards,
  onView,
  onAction,
  onAdjustWallet,
}: RewardsTableProps) {
  return (
    <Table className="min-w-260">
      <UserTableHead columns={COLUMNS} dense />
      <TableBody>
        {rewards.map((reward) => (
          <TableRow key={reward.id}>
            <TableCell className={`${CELL} max-w-64`}>
              <p className="truncate font-semibold text-foreground">
                {reward.user?.email || "Unknown User"}
              </p>
              {reward.user?.referralCode && (
                <p className="font-mono text-xs text-muted-foreground">
                  Code: {reward.user.referralCode}
                </p>
              )}
            </TableCell>
            <TableCell className={CELL}>
              <p className="font-medium text-foreground">
                {rewardTypeLabel(reward.rewardType)}
              </p>
              <RolePill role={`${reward.program} Program`} />
            </TableCell>
            <TableCell className={`${CELL} font-bold text-foreground`}>
              {formatMoney(reward.amount, reward.currency)}
            </TableCell>
            <TableCell className={`${CELL} text-xs text-muted-foreground`}>
              <p className="font-medium text-foreground">
                {reward.holdingPeriodDays > 0
                  ? `${reward.holdingPeriodDays}d hold`
                  : "No hold"}
              </p>
              {reward.availableAt && (
                <p>Avail: {formatDay(reward.availableAt)}</p>
              )}
            </TableCell>
            <TableCell className={CELL}>
              <UserStatusBadge status={reward.status} />
            </TableCell>
            <TableCell className={`${CELL} text-muted-foreground`}>
              {formatDay(reward.createdAt)}
            </TableCell>
            <TableCell className={CELL}>
              <div className="flex items-center gap-1">
                <Button
                  type="button"
                  variant="ghost"
                  size="icon-sm"
                  className="text-primary hover:bg-primary/10 hover:text-primary"
                  aria-label="View details"
                  title="View details"
                  onClick={() => onView(reward)}
                >
                  <Eye />
                </Button>
                <RewardRowMenu
                  reward={reward}
                  onAction={(action) => onAction(reward, action)}
                  onAdjustWallet={() => onAdjustWallet(reward)}
                />
              </div>
            </TableCell>
          </TableRow>
        ))}
      </TableBody>
    </Table>
  );
}
