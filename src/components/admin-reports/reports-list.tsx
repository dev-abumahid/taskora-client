import { UserListCard } from "@/components/admin-users/user-list-card";
import { useGetAdminReportsQuery } from "@/redux/apis/admin-report.api";
import type { T_admin_report_tab } from "@/types/admin-report";
import { useState } from "react";
import { ReportsTable } from "./reports-table";

type ReportsListProps = {
  status: T_admin_report_tab;
  month?: number;
  onView: (reportId: string) => void;
};

/**
 * One tab's reports with paging. The page lives here, so remounting the list
 * (new tab or month) starts again at page 1.
 */
export function ReportsList({ status, month, onView }: ReportsListProps) {
  const [page, setPage] = useState(1);
  const { data, isLoading, isFetching, isError, refetch } =
    useGetAdminReportsQuery({ page, status, month });
  const reports = data?.items ?? [];

  return (
    <UserListCard
      isLoading={isLoading}
      isFetching={isFetching}
      isError={isError && !data}
      isEmpty={reports.length === 0}
      onRetry={refetch}
      errorMessage="We couldn't load the reports."
      emptyMessage="No reports found."
      pagination={data}
      onPageChange={setPage}
    >
      <ReportsTable
        reports={reports}
        showChatHistory={status === "processed"}
        onView={(report) => onView(report.id)}
      />
    </UserListCard>
  );
}
