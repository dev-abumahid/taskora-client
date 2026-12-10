import { WalletTransactionsContent } from "@/components/provider-referrals/wallet-transactions-content";
import { RequireAuth } from "@/components/shared/require-auth";

/** All ledger transactions of the provider rewards wallet. */
export default function ProviderWalletTransactionsPage() {
  return (
    <RequireAuth>
      <WalletTransactionsContent />
    </RequireAuth>
  );
}
