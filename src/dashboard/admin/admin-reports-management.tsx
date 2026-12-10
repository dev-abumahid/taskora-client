import { ReportDetailDialog } from "@/components/admin-reports/report-detail-dialog";
import { REPORT_TABS } from "@/components/admin-reports/report-tabs";
import { ReportsList } from "@/components/admin-reports/reports-list";
import { WarningRepliesCard } from "@/components/admin-reports/warning-replies-card";
import { ReviewTabs } from "@/components/admin-verification/review-tabs";
import { useState } from "react";

/** User reports: warning replies, Pending / Processed tabs and decisions. */
export default function AdminReportsManagementPage() {
  const [viewId, setViewId] = useState<string | null>(null);

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div>
        <h1 className="text-2xl font-bold text-foreground">Reports</h1>
        <p className="text-sm text-muted-foreground">
          Review reports from users, then reject them, warn or suspend the
          reported user.
        </p>
      </div>

      <WarningRepliesCard />

      <ReviewTabs
        tabs={REPORT_TABS}
        renderTab={(status, month) => (
          <ReportsList
            key={`${status}-${month ?? "all"}`}
            status={status}
            month={month}
            onView={setViewId}
          />
        )}
      />

      <ReportDetailDialog reportId={viewId} onClose={() => setViewId(null)} />
    </div>
  );
}
