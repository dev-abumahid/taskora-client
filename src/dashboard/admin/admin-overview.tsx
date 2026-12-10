import { AdminSummaryCards } from "@/components/admin-overview/admin-summary-cards";
import { JobsChartCard } from "@/components/admin-overview/jobs-chart-card";
import { RecentActivityCard } from "@/components/admin-overview/recent-activity-card";
import { RevenueChartCard } from "@/components/admin-overview/revenue-chart-card";
import { useGetAdminDashboardSummaryQuery } from "@/redux/apis/admin.api";

/** Admin dashboard: platform totals, revenue and jobs charts, recent activity. */
export default function AdminOverViewPage() {
  const { data, isLoading, isError, refetch } =
    useGetAdminDashboardSummaryQuery();
  const summary = data?.data;

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div>
        <h1 className="text-2xl font-bold text-foreground">Dashboard</h1>
        <p className="text-sm text-muted-foreground">
          Platform users, jobs, revenue and recent activity at a glance.
        </p>
      </div>

      <AdminSummaryCards
        summary={summary}
        isLoading={isLoading}
        isError={isError}
        onRetry={refetch}
      />

      <div className="grid grid-cols-1 items-start gap-6 xl:grid-cols-2">
        <RevenueChartCard currency={summary?.currency} />
        <JobsChartCard />
      </div>

      <RecentActivityCard />
    </div>
  );
}
