import { WalletSummaryCards } from "@/components/provider-wallet/wallet-summary-cards";
import { WithdrawFundsModal } from "@/components/provider-wallet/withdraw-funds-modal";
import { WithdrawalHistoryTable } from "@/components/provider-wallet/withdrawal-history-table";
import { RequireAuth } from "@/components/shared/require-auth";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import {
  useGetWalletSummaryQuery,
  useGetWalletWithdrawalsQuery,
} from "@/redux/apis/wallet.api";
import type { T_wallet_summary } from "@/types/wallet";
import { cn } from "cn";
import { CheckCircle2, RefreshCw, X } from "lucide-react";
import { useState } from "react";

const PAGE_LIMIT = 10;

const DEFAULT_WALLET: T_wallet_summary = {
  availableBalance: 0,
  pendingBalance: 0,
  reservedBalance: 0,
  withdrawnTotal: 0,
  reversedTotal: 0,
  currency: "AUD",
  withdrawalEnabled: true,
  minimumWithdrawalAmount: 10,
};

function ProviderWalletContent() {
  const [page, setPage] = useState(1);
  const [withdrawOpen, setWithdrawOpen] = useState(false);
  const [successMessage, setSuccessMessage] = useState<string | null>(null);

  const walletQuery = useGetWalletSummaryQuery();
  const withdrawalsQuery = useGetWalletWithdrawalsQuery({
    page,
    limit: PAGE_LIMIT,
  });

  const isInitialLoading =
    (walletQuery.isLoading && !walletQuery.data) ||
    (withdrawalsQuery.isLoading && !withdrawalsQuery.data);

  const isRefreshing =
    walletQuery.isFetching || withdrawalsQuery.isFetching;

  const handleRefresh = () => {
    void walletQuery.refetch();
    void withdrawalsQuery.refetch();
  };

  if (isInitialLoading) {
    return (
      <div className="flex flex-col gap-6 py-4 lg:py-6" aria-busy="true">
        <div className="flex items-center justify-between">
          <Skeleton className="h-8 w-48" />
          <Skeleton className="size-9 rounded-md" />
        </div>
        <div className="grid grid-cols-1 gap-4 lg:grid-cols-2 lg:gap-6">
          <Skeleton className="h-56 rounded-xl" />
          <Skeleton className="h-56 rounded-xl" />
        </div>
        <Skeleton className="h-72 rounded-xl" />
      </div>
    );
  }

  const wallet = walletQuery.data ?? DEFAULT_WALLET;

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex items-center justify-between gap-4">
        <h1 className="text-2xl font-bold text-foreground">Provider Wallet</h1>
        <Button
          type="button"
          variant="outline"
          size="icon"
          onClick={handleRefresh}
          disabled={isRefreshing}
          aria-label="Refresh wallet"
          title="Refresh"
        >
          <RefreshCw
            className={cn("size-4", isRefreshing && "animate-spin")}
            aria-hidden
          />
        </Button>
      </div>

      {successMessage && (
        <div
          role="status"
          className="flex items-center justify-between gap-3 rounded-xl border border-success/40 bg-success/10 px-4 py-3 text-sm font-medium text-success"
        >
          <div className="flex items-center gap-2">
            <CheckCircle2 className="size-4 shrink-0" aria-hidden />
            <span>{successMessage}</span>
          </div>
          <Button
            type="button"
            variant="ghost"
            size="icon-xs"
            onClick={() => setSuccessMessage(null)}
            aria-label="Dismiss notification"
            className="text-success hover:bg-success/15 hover:text-success"
          >
            <X className="size-4" aria-hidden />
          </Button>
        </div>
      )}

      <WalletSummaryCards
        wallet={wallet}
        onWithdrawClick={() => setWithdrawOpen(true)}
      />

      <WithdrawalHistoryTable
        data={withdrawalsQuery.data}
        isLoading={withdrawalsQuery.isLoading}
        isError={withdrawalsQuery.isError}
        onRetry={() => void withdrawalsQuery.refetch()}
        page={page}
        onPageChange={setPage}
      />

      <WithdrawFundsModal
        wallet={wallet}
        open={withdrawOpen}
        onOpenChange={setWithdrawOpen}
        onSuccess={(message) => setSuccessMessage(message)}
      />
    </div>
  );
}

/** Provider Wallet & Withdrawals page, ported from old_flutter provider_withdrawal_wallet_web_page.dart. */
export default function ProviderWalletPage() {
  return (
    <RequireAuth>
      <ProviderWalletContent />
    </RequireAuth>
  );
}
