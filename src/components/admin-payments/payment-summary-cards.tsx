import { AdminStatCard } from "@/components/admin-shared/admin-stat-card";
import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { formatMoney } from "@/lib/format";
import { useGetAdminPaymentSummaryQuery } from "@/redux/apis/admin.api";
import { ArrowLeftRight, BadgeDollarSign, TrendingUp } from "lucide-react";

const count = new Intl.NumberFormat("en-AU");

/** Total earnings, transaction count and refunds. */
export function PaymentSummaryCards() {
  const { data, isLoading, isError, refetch } =
    useGetAdminPaymentSummaryQuery();
  const summary = data?.data;
  // Summary amounts arrive in cents.
  const money = (cents: number) =>
    formatMoney(cents / 100, summary?.currency || "AUD");

  return (
    <QueryState
      isLoading={isLoading}
      isError={isError}
      isEmpty={!summary}
      onRetry={refetch}
      loading={
        <div className="grid gap-4 sm:grid-cols-3" aria-busy="true">
          {Array.from({ length: 3 }, (_, index) => (
            <Skeleton key={index} className="h-28 rounded-xl" />
          ))}
        </div>
      }
      errorMessage="We couldn't load the payment summary."
      emptyMessage="No payment summary available."
      className="min-h-28 rounded-xl border bg-card"
    >
      {summary && (
        <div className="grid gap-4 sm:grid-cols-3">
          <AdminStatCard
            label="Total Earnings"
            value={money(summary.platformRevenue)}
            icon={TrendingUp}
            iconClassName="bg-success/15 text-success"
          />
          <AdminStatCard
            label="Transactions"
            value={count.format(summary.totalTransactions)}
            icon={ArrowLeftRight}
            iconClassName="bg-primary/10 text-primary"
          />
          <AdminStatCard
            label="Refunded"
            value={money(summary.totalRefunded)}
            icon={BadgeDollarSign}
            iconClassName="bg-destructive/10 text-destructive"
          />
        </div>
      )}
    </QueryState>
  );
}
