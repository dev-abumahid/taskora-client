import { useGetAdminJobsChartQuery } from "@/redux/apis/admin.api";
import { useState } from "react";
import { DashboardChartCard } from "./dashboard-chart-card";
import { JobsBarChart } from "./jobs-bar-chart";

/** Completed vs active jobs per month for a chosen year. */
export function JobsChartCard() {
  const [year, setYear] = useState(() => new Date().getFullYear());
  const { data, isFetching, isError, refetch } =
    useGetAdminJobsChartQuery(year);
  const chart = data?.data;
  const months = chart?.jobsOverview ?? [];

  return (
    <DashboardChartCard
      title="Jobs Overview"
      subtitle="Completed vs active jobs"
      year={year}
      onYearChange={setYear}
      changePercent={chart?.jobChangePercent}
      isLoading={isFetching}
      isError={isError}
      isEmpty={months.length === 0}
      onRetry={refetch}
      errorMessage="We couldn't load the jobs chart."
      emptyMessage="No job data available."
    >
      <JobsBarChart months={months} year={year} />
    </DashboardChartCard>
  );
}
