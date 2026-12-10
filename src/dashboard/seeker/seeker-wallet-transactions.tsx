import { WalletTransactionsContent } from "@/components/provider-referrals/wallet-transactions-content";

/** All ledger transactions of the seeker cashback wallet. */
export default function SeekerWalletTransactionsPage() {
  return <WalletTransactionsContent program="seeker" />;
}
