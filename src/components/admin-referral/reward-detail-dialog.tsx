import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { QueryState } from "@/components/shared/query-state";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Skeleton } from "@/components/ui/skeleton";
import { getApiErrorMessage } from "@/lib/api-error";
import { useGetAdminRewardQuery } from "@/redux/apis/admin-referral.api";
import { formatDateTime } from "./referral-date";
import { RewardFraudFlags } from "./reward-fraud-flags";
import { RewardHero } from "./reward-hero";
import { rewardTypeLabel } from "./reward-options";
import { RewardQualifyingJobs } from "./reward-qualifying-jobs";
import { RewardRecipient } from "./reward-recipient";
import { RolePill } from "./role-pill";

type RewardDetailDialogProps = {
  rewardId: string | null;
  onClose: () => void;
};

/** Everything about one reward: amount, owner, qualifying jobs and flags. */
export function RewardDetailDialog({
  rewardId,
  onClose,
}: RewardDetailDialogProps) {
  const { data, isLoading, isError, error, refetch } = useGetAdminRewardQuery(
    rewardId ?? "",
    { skip: !rewardId },
  );
  const detail = data && data.reward.id === rewardId ? data : undefined;
  const reward = detail?.reward;

  return (
    <Dialog
      open={rewardId !== null}
      onOpenChange={(open) => !open && onClose()}
    >
      <DialogContent className="max-h-[90dvh] overflow-y-auto sm:max-w-2xl">
        <DialogHeader>
          <div className="flex flex-wrap items-center gap-2 pr-6">
            <DialogTitle>
              {reward ? rewardTypeLabel(reward.rewardType) : "Reward Details"}
            </DialogTitle>
            {reward && (
              <>
                <RolePill role={reward.program} />
                <UserStatusBadge status={reward.status} />
              </>
            )}
          </div>
          <DialogDescription className="space-y-0.5 text-xs">
            <span className="block font-mono break-all">
              Reward ID: {rewardId}
            </span>
            <span className="block">
              Created: {formatDateTime(reward?.createdAt, "...")}
            </span>
          </DialogDescription>
        </DialogHeader>

        <QueryState
          isLoading={isLoading || (!detail && !isError)}
          isError={isError && !detail}
          isEmpty={!detail}
          onRetry={refetch}
          loading={
            <div className="space-y-3" aria-busy="true">
              <Skeleton className="h-36 rounded-xl" />
              <Skeleton className="h-24 rounded-xl" />
              <Skeleton className="h-20 rounded-xl" />
            </div>
          }
          errorMessage={getApiErrorMessage(
            error,
            "Failed to load reward details.",
          )}
          emptyMessage=""
        >
          {detail && (
            <div className="space-y-4">
              <RewardHero reward={detail.reward} />
              {detail.reward.user && (
                <RewardRecipient user={detail.reward.user} />
              )}
              {detail.qualifyingJobs.length > 0 && (
                <RewardQualifyingJobs
                  jobs={detail.qualifyingJobs}
                  currency={detail.reward.currency}
                />
              )}
              <RewardFraudFlags flags={detail.fraudFlags} />
            </div>
          )}
        </QueryState>

        <DialogFooter>
          <DialogClose asChild>
            <Button type="button" variant="outline">
              Close
            </Button>
          </DialogClose>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
