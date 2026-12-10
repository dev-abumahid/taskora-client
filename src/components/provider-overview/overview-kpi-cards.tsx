import { Skeleton } from "@/components/ui/skeleton";
import { formatCurrency } from "@/lib/format";
import type { T_payment_summary } from "@/types/payment";
import type { T_bid_counts, T_service_counts } from "@/types/provider";
import type { T_wallet_summary } from "@/types/wallet";
import { Briefcase, DollarSign, Gavel, Wallet } from "lucide-react";
import type { ReactNode } from "react";
import { Link } from "react-router";

type OverviewKpiCardsProps = {
  paymentSummary?: T_payment_summary;
  walletSummary?: T_wallet_summary;
  serviceCounts?: T_service_counts;
  bidCounts?: T_bid_counts;
  isLoading: boolean;
};

/** Four-column KPI summary row for earnings, wallet, services, and bids. */
export function OverviewKpiCards({
  paymentSummary,
  walletSummary,
  serviceCounts,
  bidCounts,
  isLoading,
}: OverviewKpiCardsProps) {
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

  const currency = paymentSummary?.currency ?? walletSummary?.currency ?? "AUD";
  const activeServices =
    (serviceCounts?.to_do ?? 0) + (serviceCounts?.in_progress ?? 0);
  const completedServices = serviceCounts?.completed ?? 0;
  const activeBids = bidCounts?.bidding ?? 0;
  const acceptedBids = bidCounts?.accepted ?? 0;

  return (
    <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
      <KpiCard
        title="Total Earnings"
        value={formatCurrency(paymentSummary?.totalEarnings ?? 0, currency)}
        subtitle={`Pending: ${formatCurrency(paymentSummary?.totalPending ?? 0, currency)}`}
        icon={<DollarSign className="size-5 text-primary" aria-hidden />}
        to="/dashboard/provider/payment"
      />
      <KpiCard
        title="Wallet Balance"
        value={`$${(walletSummary?.availableBalance ?? 0).toFixed(2)} ${currency}`}
        subtitle={`Withdrawn: $${(walletSummary?.withdrawnTotal ?? 0).toFixed(2)}`}
        icon={<Wallet className="size-5 text-primary" aria-hidden />}
        to="/dashboard/provider/wallet"
      />
      <KpiCard
        title="Active Services"
        value={String(activeServices)}
        subtitle={`${completedServices} completed`}
        icon={<Briefcase className="size-5 text-primary" aria-hidden />}
        to="/dashboard/provider/service"
      />
      <KpiCard
        title="Active Bids"
        value={String(activeBids)}
        subtitle={`${acceptedBids} accepted`}
        icon={<Gavel className="size-5 text-primary" aria-hidden />}
        to="/dashboard/provider/bid"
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
