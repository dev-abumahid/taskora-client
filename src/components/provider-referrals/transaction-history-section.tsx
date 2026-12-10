import { useGetWalletTransactionsQuery } from "@/redux/apis/wallet.api";
import { HistoryCard } from "./history-card";
import { TransactionItem } from "./transaction-item";
import { REWARD_PROGRAMS, type T_reward_program } from "./reward-programs";
import { PREVIEW_LIMIT } from "./wallet-filters";

/** "Transactions" tab: latest ledger entries; "View all" opens their page. */
export function TransactionHistorySection({
  program = "provider",
}: {
  program?: T_reward_program;
}) {
  const config = REWARD_PROGRAMS[program];
  const { data, isLoading, isError, refetch } = useGetWalletTransactionsQuery(
    { walletType: config.walletType, page: 1, limit: PREVIEW_LIMIT },
    { refetchOnMountOrArgChange: true },
  );
  const items = data?.items ?? [];

  return (
    <HistoryCard
      title={config.ledgerTitle}
      total={data?.total ?? 0}
      shown={items.length}
      viewAll={{ to: config.transactionsPath }}
      isLoading={isLoading}
      isError={isError}
      onRetry={refetch}
      errorMessage="Failed to load transactions."
      emptyTitle="No transactions found"
      emptyMessage="Transactions will appear here when balance activities occur."
      totalNoun="transactions"
    >
      {items.map((tx) => (
        <TransactionItem key={tx.id} tx={tx} />
      ))}
    </HistoryCard>
  );
}
