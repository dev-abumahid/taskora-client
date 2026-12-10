import { useGetAdminRevenueChartQuery } from "@/redux/apis/admin.api";
import { useState } from "react";
import { DashboardChartCard } from "./dashboard-chart-card";
import { RevenueLineChart } from "./revenue-line-chart";

/** Monthly platform revenue for a chosen year. */
export function RevenueChartCard({ currency }: { currency?: string }) {
  const [year, setYear] = useState(() => new Date().getFullYear());
  const { data, isFetching, isError, refetch } =
    useGetAdminRevenueChartQuery(year);
  const chart = data?.data;
  const points = chart?.monthlyRevenue ?? [];

  return (
    <DashboardChartCard
      title="Revenue"
      subtitle="Monthly platform revenue"
      year={year}
      onYearChange={setYear}
      changePercent={chart?.revenueChangePercent}
      isLoading={isFetching}
      isError={isError}
      isEmpty={points.length === 0}
      onRetry={refetch}
      errorMessage="We couldn't load the revenue chart."
      emptyMessage="No revenue data available."
    >
      <RevenueLineChart points={points} year={year} currency={currency} />
    </DashboardChartCard>
  );
}
