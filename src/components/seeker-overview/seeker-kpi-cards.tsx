import { Skeleton } from "@/components/ui/skeleton";
import { PATHS } from "@/routes/paths";
import type { T_payment_counts, T_request_counts } from "@/types/seeker";
import type { T_wallet_summary } from "@/types/wallet";
import { Briefcase, CreditCard, Gavel, Wallet } from "lucide-react";
import type { ReactNode } from "react";
import { Link } from "react-router";

type SeekerKpiCardsProps = {
  requestCounts?: T_request_counts;
  paymentCounts?: T_payment_counts;
  walletSummary?: T_wallet_summary;
  activeBiddingTotal: number;
  totalBidsReceived: number;
  isLoading: boolean;
};

/** Four-column KPI summary row for requests, active biddings, payments due, and wallet. */
export function SeekerKpiCards({
  requestCounts,
  paymentCounts,
  walletSummary,
  activeBiddingTotal,
  totalBidsReceived,
  isLoading,
}: SeekerKpiCardsProps) {
  if (isLoading) {
    return (
      <div
        className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4"
        aria-busy="true"
      >
        {Array.from({ length: 4 }, (_, index) => (
          <Skeleton key={index} className="h-32 rounded-xl" />
        ))}
      </div>
    );
  }

  const currency = walletSummary?.currency ?? "AUD";
  const activeRequests =
    (requestCounts?.requested ?? 0) + (requestCounts?.in_progress ?? 0);
  const completedRequests = requestCounts?.completed ?? 0;
  const duePayments = paymentCounts?.due ?? 0;
  const paidPayments = paymentCounts?.paid ?? 0;

  return (
    <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
      <KpiCard
        title="Active Requests"
        value={String(activeRequests)}
        subtitle={`${completedRequests} completed`}
        icon={<Briefcase className="size-5 text-primary" aria-hidden />}
        to={PATHS.seekerRequestedServices}
      />
      <KpiCard
        title="Active Biddings"
        value={String(activeBiddingTotal)}
        subtitle={`${totalBidsReceived} ${totalBidsReceived === 1 ? "bid" : "bids"} received`}
        icon={<Gavel className="size-5 text-primary" aria-hidden />}
        to={PATHS.seekerActiveBidding}
      />
      <KpiCard
        title="Payments Due"
        value={String(duePayments)}
        subtitle={`${paidPayments} paid`}
        icon={<CreditCard className="size-5 text-primary" aria-hidden />}
        to="/dashboard/seeker/payment?tab=due"
      />
      <KpiCard
        title="Rewards Wallet"
        value={`$${(walletSummary?.availableBalance ?? 0).toFixed(2)} ${currency}`}
        subtitle={`Pending: $${(walletSummary?.pendingBalance ?? 0).toFixed(2)}`}
        icon={<Wallet className="size-5 text-primary" aria-hidden />}
        to={PATHS.seekerWallet}
      />
    </div>
  );
}

function KpiCard({
  title,
  value,
  subtitle,
  icon,
  to,
}: {
  title: string;
  value: string;
  subtitle: string;
  icon: ReactNode;
  to: string;
}) {
  return (
    <Link
      to={to}
      className="flex flex-col justify-between gap-3 rounded-xl border bg-card p-5 shadow-xs transition-colors hover:border-primary/40 hover:bg-accent/20"
    >
      <div className="flex items-center justify-between gap-2">
        <span className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
          {title}
        </span>
        <div className="rounded-lg bg-accent p-2">{icon}</div>
      </div>
      <div>
        <p className="text-2xl font-bold text-foreground">{value}</p>
        <p className="mt-1 text-xs text-muted-foreground">{subtitle}</p>
      </div>
    </Link>
  );
}
