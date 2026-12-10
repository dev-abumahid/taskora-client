import { DetailsBackButton } from "@/components/provider-feed-details/details-back-button";
import { QueryState } from "@/components/shared/query-state";
import { Button } from "@/components/ui/button";
import { useGetWalletTransactionsQuery } from "@/redux/apis/wallet.api";
import { RotateCw } from "lucide-react";
import { useState } from "react";
import { DateRangeFilter } from "./date-range-filter";
import { toBounds, type T_date_range } from "./date-range";
import { FilterSelect } from "./filter-select";
import { ListSkeleton } from "./list-skeleton";
import { TransactionItem } from "./transaction-item";
import { TransactionsPager } from "./transactions-pager";
import { REWARD_PROGRAMS, type T_reward_program } from "./reward-programs";
import { ALL, DIALOG_LIMIT, filterParam } from "./wallet-filters";

/** Every ledger entry: type and date filters, refresh, 10 per page. */
export function WalletTransactionsContent({
  program = "provider",
}: {
  program?: T_reward_program;
}) {
  const config = REWARD_PROGRAMS[program];
  const [transactionType, setTransactionType] = useState(ALL);
  const [range, setRange] = useState<T_date_range | null>(null);
  const [page, setPage] = useState(1);
  const { data, isLoading, isFetching, isError, refetch } =
    useGetWalletTransactionsQuery(
      {
        walletType: config.walletType,
        page,
        limit: DIALOG_LIMIT,
        transactionType: filterParam(transactionType),
        ...toBounds(range),
      },
      { refetchOnMountOrArgChange: true },
    );
  const total = data?.total ?? 0;

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <header className="flex items-center gap-3">
        <DetailsBackButton fallback={config.rewardsPath} />
        <div className="min-w-0">
          <h1 className="font-sans text-lg font-bold text-foreground sm:text-xl">
            {config.ledgerPageTitle}
          </h1>
          {data && (
            <p className="text-xs text-muted-foreground">
              Total {total} transaction{total === 1 ? "" : "s"} found
            </p>
          )}
        </div>
      </header>

      <section className="overflow-hidden rounded-xl border bg-card shadow-xs">
        <div className="flex flex-col gap-2 border-b p-4 sm:flex-row sm:items-center sm:px-5">
          <FilterSelect
            className="sm:w-auto sm:flex-1"
            label="Transaction type"
            value={transactionType}
            options={config.transactionTypeOptions}
            onChange={(value) => {
              setTransactionType(value);
              setPage(1);
            }}
          />
          <div className="flex gap-2">
            <div className="flex-1">
              <DateRangeFilter
                value={range}
                onChange={(value) => {
                  setRange(value);
                  setPage(1);
                }}
              />
            </div>
            <Button
              variant="ghost"
              size="icon"
              aria-label="Refresh"
              title="Refresh"
              disabled={isFetching}
              onClick={refetch}
            >
              <RotateCw className={isFetching ? "animate-spin" : undefined} />
            </Button>
          </div>
        </div>

        <QueryState
          isLoading={isLoading}
          isError={isError}
          isEmpty={!data?.items.length}
          onRetry={refetch}
          loading={<ListSkeleton rows={6} />}
          errorMessage="Failed to load transactions."
          emptyMessage="No transactions match this filter."
        >
          <ul
            aria-busy={isFetching}
            className="divide-y transition-opacity aria-busy:opacity-60"
          >
            {data?.items.map((tx) => (
              <TransactionItem key={tx.id} tx={tx} />
            ))}
          </ul>
        </QueryState>

        {data && total > 0 && (
          <TransactionsPager
            page={page}
            limit={DIALOG_LIMIT}
            total={total}
            totalPages={data.totalPages}
            onPageChange={setPage}
            disabled={isFetching}
          />
        )}
      </section>
    </div>
  );
}
