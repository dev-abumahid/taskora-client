import { useGetReferredUsersQuery } from "@/redux/apis/wallet.api";
import { useState } from "react";
import { HistoryCard } from "./history-card";
import { HistoryDialog } from "./history-dialog";
import { ReferredUserItem } from "./referred-user-item";
import { ReferredUsersDialogBody } from "./referred-users-dialog";
import { REWARD_PROGRAMS, type T_reward_program } from "./reward-programs";
import { PREVIEW_LIMIT } from "./wallet-filters";

/** The 5 latest people referred in a program; all of them in a dialog. */
export function ReferredProvidersCard({
  program = "provider",
}: {
  program?: T_reward_program;
}) {
  const config = REWARD_PROGRAMS[program];
  const [open, setOpen] = useState(false);
  const { data, isLoading, isError, refetch } = useGetReferredUsersQuery(
    { program, page: 1, limit: PREVIEW_LIMIT },
    { refetchOnMountOrArgChange: true },
  );
  const items = data?.items ?? [];

  return (
    <>
      <HistoryCard
        title={config.referredTitle}
        total={data?.total ?? 0}
        shown={items.length}
        viewAll={{ onClick: () => setOpen(true) }}
        isLoading={isLoading}
        isError={isError}
        onRetry={refetch}
        errorMessage={`Failed to load referred ${config.referredNoun}.`}
        emptyTitle={config.referredEmptyTitle}
        emptyMessage={config.referredEmptyMessage}
        totalNoun={config.referredNoun}
      >
        {items.map((user) => (
          <ReferredUserItem key={user.id} user={user} />
        ))}
      </HistoryCard>
      <HistoryDialog
        open={open}
        onOpenChange={setOpen}
        title={config.referredTitle}
        description="Everyone who signed up with your referral link."
      >
        <ReferredUsersDialogBody program={program} />
      </HistoryDialog>
    </>
  );
}
