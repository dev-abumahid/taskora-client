import { AdminStatCard } from "@/components/admin-shared/admin-stat-card";
import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { formatMoney } from "@/lib/format";
import type { T_admin_dashboard_summary } from "@/types/admin";
import {
  BriefcaseBusiness,
  DollarSign,
  ShieldAlert,
  Users,
} from "lucide-react";

const count = new Intl.NumberFormat("en-AU");

type AdminSummaryCardsProps = {
  summary?: T_admin_dashboard_summary;
  isLoading: boolean;
  isError: boolean;
  onRetry: () => void;
};

/** Users, jobs, revenue and verification totals across the platform. */
export function AdminSummaryCards({
  summary,
  isLoading,
  isError,
  onRetry,
}: AdminSummaryCardsProps) {
  return (
    <QueryState
      isLoading={isLoading}
      isError={isError}
      isEmpty={!summary}
      onRetry={onRetry}
      loading={
        <div
          className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4"
          aria-busy="true"
        >
          {Array.from({ length: 4 }, (_, index) => (
            <Skeleton key={index} className="h-32 rounded-xl" />
          ))}
        </div>
      }
      errorMessage="We couldn't load the dashboard summary."
      emptyMessage="No summary data available."
      className="min-h-32 rounded-xl border bg-card"
    >
      {summary && <SummaryGrid summary={summary} />}
    </QueryState>
  );
}

function SummaryGrid({ summary }: { summary: T_admin_dashboard_summary }) {
  const { user, jobs, revenue, pending_verifications: verifications } = summary;
  // Revenue arrives in cents.
  const money = (cents: number) => formatMoney(cents / 100, summary.currency);

  return (
    <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
      <AdminStatCard
        label="Total users"
        value={count.format(user.total)}
        detail={`${count.format(user.seeker)} seekers · ${count.format(user.provider)} providers`}
        icon={Users}
        iconClassName="bg-success/15 text-success"
      />
      <AdminStatCard
        label="Total jobs"
        value={count.format(jobs.total)}
        detail={`${count.format(jobs.seeker)} seekers · ${count.format(jobs.provider)} providers`}
        icon={BriefcaseBusiness}
        iconClassName="bg-primary/10 text-primary"
      />
      <AdminStatCard
        label="Total revenue"
        value={money(revenue.total)}
        detail={`${money(revenue.seeker)} seekers · ${money(revenue.provider)} providers`}
        icon={DollarSign}
        iconClassName="bg-chart-3/15 text-chart-3"
      />
      <AdminStatCard
        label="Pending verifications"
        value={count.format(verifications.total)}
        detail={`${count.format(verifications.pending)} pending · ${count.format(verifications.verified)} verified`}
        icon={ShieldAlert}
        iconClassName="bg-brand-orange/15 text-brand-orange"
      />
    </div>
  );
}
