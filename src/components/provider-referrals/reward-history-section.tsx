import { useGetWalletRewardsQuery } from "@/redux/apis/wallet.api";
import { useState } from "react";
import { HistoryCard } from "./history-card";
import { HistoryDialog } from "./history-dialog";
import { RewardHistoryDialogBody } from "./reward-history-dialog";
import { RewardItem } from "./reward-item";
import { REWARD_PROGRAMS, type T_reward_program } from "./reward-programs";
import { PREVIEW_LIMIT } from "./wallet-filters";

/** "Reward History" tab: latest rewards, all of them in a dialog. */
export function RewardHistorySection({
  program = "provider",
}: {
  program?: T_reward_program;
}) {
  const config = REWARD_PROGRAMS[program];
  const [open, setOpen] = useState(false);
  const { data, isLoading, isError, refetch } = useGetWalletRewardsQuery(
    { program, page: 1, limit: PREVIEW_LIMIT },
    { refetchOnMountOrArgChange: true },
  );
  const items = data?.items ?? [];

  return (
    <>
      <HistoryCard
        title={config.rewardHistoryTitle}
        total={data?.total ?? 0}
        shown={items.length}
        viewAll={{ onClick: () => setOpen(true) }}
        isLoading={isLoading}
        isError={isError}
        onRetry={refetch}
        errorMessage="Failed to load rewards."
        emptyTitle="No reward records found"
        emptyMessage="Rewards will appear here once qualifying referral or task activities occur."
      >
        {items.map((reward) => (
          <RewardItem key={reward.id} reward={reward} />
        ))}
      </HistoryCard>
      <HistoryDialog
        open={open}
        onOpenChange={setOpen}
        title={config.rewardDialogTitle}
        description={config.rewardDialogDescription}
      >
        <RewardHistoryDialogBody program={program} />
      </HistoryDialog>
    </>
  );
}
