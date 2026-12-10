import { useGetReferredUsersQuery } from "@/redux/apis/wallet.api";
import { useState } from "react";
import { HistoryCard } from "./history-card";
import { HistoryDialog } from "./history-dialog";
import { ReferredUserItem } from "./referred-user-item";
import { ReferredUsersDialogBody } from "./referred-users-dialog";
import { PREVIEW_LIMIT } from "./wallet-filters";

const EMPTY = "Share your referral link above to earn rewards!";

/** The 5 latest referred providers; all of them in a dialog. */
export function ReferredProvidersCard() {
  const [open, setOpen] = useState(false);
  const { data, isLoading, isError, refetch } = useGetReferredUsersQuery(
    { page: 1, limit: PREVIEW_LIMIT },
    { refetchOnMountOrArgChange: true },
  );
  const items = data?.items ?? [];

  return (
    <>
      <HistoryCard
        title="Your Referred Providers"
        total={data?.total ?? 0}
        shown={items.length}
        viewAll={{ onClick: () => setOpen(true) }}
        isLoading={isLoading}
        isError={isError}
        onRetry={refetch}
        errorMessage="Failed to load referred providers."
        emptyTitle="No referred providers yet"
        emptyMessage={EMPTY}
        totalNoun="providers"
      >
        {items.map((user) => (
          <ReferredUserItem key={user.id} user={user} />
        ))}
      </HistoryCard>
      <HistoryDialog
        open={open}
        onOpenChange={setOpen}
        title="Your Referred Providers"
        description="Everyone who signed up with your referral link."
      >
        <ReferredUsersDialogBody />
      </HistoryDialog>
    </>
  );
}
