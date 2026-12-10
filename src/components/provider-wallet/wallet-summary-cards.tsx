import { Button } from "@/components/ui/button";
import type { T_wallet_summary } from "@/types/wallet";
import { CheckCircle2, Info, ShieldCheck, Wallet } from "lucide-react";
import { useState } from "react";

type WalletSummaryCardsProps = {
  wallet: T_wallet_summary;
  onWithdrawClick: () => void;
};

/** Available Balance and Total Withdrawn summary cards for Provider Wallet. */
export function WalletSummaryCards({
  wallet,
  onWithdrawClick,
}: WalletSummaryCardsProps) {
  const [notice, setNotice] = useState<string | null>(null);

  const handleWithdrawPress = () => {
    if (!wallet.withdrawalEnabled) {
      setNotice("Withdrawals are currently disabled by the administration.");
      return;
    }
    if (wallet.availableBalance <= 0) {
      setNotice("No available balance to withdraw.");
      return;
    }
    if (wallet.availableBalance < wallet.minimumWithdrawalAmount) {
      setNotice(
        `Available balance is below minimum withdrawal amount ($${wallet.minimumWithdrawalAmount.toFixed(2)}).`,
      );
      return;
    }
    setNotice(null);
    onWithdrawClick();
  };

  return (
    <div className="grid grid-cols-1 gap-4 lg:grid-cols-2 lg:gap-6">
      {/* Available Balance Card */}
      <div className="flex flex-col gap-4 rounded-xl border-2 border-primary/35 bg-card p-6 shadow-xs">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div className="flex items-center gap-2.5">
            <div className="rounded-lg bg-accent p-2 text-primary">
              <Wallet className="size-5" aria-hidden />
            </div>
            <h2 className="text-base font-semibold text-foreground">
              Available Balance
            </h2>
          </div>

          <span
            className={
              wallet.withdrawalEnabled
                ? "rounded-full bg-accent px-2.5 py-0.5 text-xs font-semibold text-primary"
                : "rounded-full bg-warning/15 px-2.5 py-0.5 text-xs font-semibold text-warning"
            }
          >
            {wallet.withdrawalEnabled ? "Withdrawable" : "Withdrawal Disabled"}
          </span>
        </div>

        <p className="text-3xl font-bold text-primary">
          ${wallet.availableBalance.toFixed(2)} {wallet.currency}
        </p>

        <p className="text-xs text-muted-foreground">
          Min. withdrawal: ${wallet.minimumWithdrawalAmount.toFixed(2)}{" "}
          {wallet.currency}
        </p>

        {!wallet.withdrawalEnabled && (
          <div className="flex items-start gap-2 rounded-lg border border-warning/30 bg-warning/10 px-3 py-2 text-xs font-medium text-warning">
            <Info className="mt-0.5 size-4 shrink-0" aria-hidden />
            <span>
              Withdrawals are currently disabled by the administration.
            </span>
          </div>
        )}

        {notice && wallet.withdrawalEnabled && (
          <p role="alert" className="text-xs font-medium text-warning">
            {notice}
          </p>
        )}

        <Button
          type="button"
          onClick={handleWithdrawPress}
          variant={wallet.withdrawalEnabled ? "default" : "secondary"}
          className="mt-auto h-10 w-full"
        >
          Withdraw Funds
        </Button>
      </div>

      {/* Total Withdrawn Card */}
      <div className="flex flex-col gap-4 rounded-xl border bg-card p-6 shadow-xs">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div className="flex items-center gap-2.5">
            <div className="rounded-lg bg-accent p-2 text-primary">
              <CheckCircle2 className="size-5" aria-hidden />
            </div>
            <h2 className="text-base font-semibold text-foreground">
              Total Withdrawn
            </h2>
          </div>

          <span className="rounded-full bg-accent px-2.5 py-0.5 text-xs font-semibold text-primary">
            Lifetime
          </span>
        </div>

        <p className="text-3xl font-bold text-foreground">
          ${wallet.withdrawnTotal.toFixed(2)} {wallet.currency}
        </p>

        <p className="text-xs text-muted-foreground">
          Total payout received into payout bank.
        </p>

        <div className="mt-auto flex items-center gap-2 rounded-lg border bg-muted/50 px-3 py-2.5 text-xs text-muted-foreground">
          <ShieldCheck className="size-4 shrink-0 text-primary" aria-hidden />
          <span>Transferred securely to your payout bank via Stripe</span>
        </div>
      </div>
    </div>
  );
}
