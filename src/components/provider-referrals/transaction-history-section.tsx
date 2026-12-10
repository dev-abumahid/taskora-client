import { useGetWalletTransactionsQuery } from "@/redux/apis/wallet.api";
import { PATHS } from "@/routes/paths";
import { HistoryCard } from "./history-card";
import { TransactionItem } from "./transaction-item";
import { PREVIEW_LIMIT } from "./wallet-filters";

/** "Transactions" tab: latest ledger entries; "View all" opens their page. */
export function TransactionHistorySection() {
  const { data, isLoading, isError, refetch } = useGetWalletTransactionsQuery(
    { page: 1, limit: PREVIEW_LIMIT },
    { refetchOnMountOrArgChange: true },
  );
  const items = data?.items ?? [];

  return (
    <HistoryCard
      title="Ledger Transactions"
      total={data?.total ?? 0}
      shown={items.length}
      viewAll={{ to: PATHS.providerWalletTransactions }}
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
