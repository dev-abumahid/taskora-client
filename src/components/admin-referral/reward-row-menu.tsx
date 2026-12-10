import { Button } from "@/components/ui/button";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import type { T_admin_reward, T_reward_action } from "@/types/admin-referral";
import {
  CircleCheck,
  CirclePause,
  CircleX,
  MoreVertical,
  WalletCards,
} from "lucide-react";
import { rewardActions } from "./reward-options";

type RewardRowMenuProps = {
  reward: T_admin_reward;
  onAction: (action: T_reward_action) => void;
  onAdjustWallet: () => void;
};

/** Approve / hold / reject while the reward is open, and wallet adjustment. */
export function RewardRowMenu({
  reward,
  onAction,
  onAdjustWallet,
}: RewardRowMenuProps) {
  const allowed = rewardActions(reward);
  const hasActions = allowed.approve || allowed.hold || allowed.reject;
  if (!hasActions && !reward.user) return null;

  return (
    <DropdownMenu modal={false}>
      <DropdownMenuTrigger asChild>
        <Button
          type="button"
          variant="ghost"
          size="icon-sm"
          aria-label="More actions"
          title="More actions"
          className="text-muted-foreground"
        >
          <MoreVertical />
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" className="w-52">
        {allowed.approve && (
          <DropdownMenuItem onSelect={() => onAction("approve")}>
            <CircleCheck className="text-success" aria-hidden />
            Approve Reward
          </DropdownMenuItem>
        )}
        {allowed.hold && (
          <DropdownMenuItem onSelect={() => onAction("hold")}>
            <CirclePause className="text-warning" aria-hidden />
            Place on Hold
          </DropdownMenuItem>
        )}
        {allowed.reject && (
          <DropdownMenuItem
            variant="destructive"
            onSelect={() => onAction("reject")}
          >
            <CircleX aria-hidden />
            Reject Reward
          </DropdownMenuItem>
        )}
        {reward.user && (
          <>
            {hasActions && <DropdownMenuSeparator />}
            <DropdownMenuItem onSelect={onAdjustWallet}>
              <WalletCards aria-hidden />
              Adjust User Wallet
            </DropdownMenuItem>
          </>
        )}
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
