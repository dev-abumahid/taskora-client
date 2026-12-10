import { ExportReportDialog } from "@/components/admin-referral/export-report-dialog";
import { OverviewSkeleton } from "@/components/admin-referral/overview-skeleton";
import { OverviewStatCards } from "@/components/admin-referral/overview-stat-cards";
import { ReferralFunnelCard } from "@/components/admin-referral/referral-funnel-card";
import { ReferralRangeBar } from "@/components/admin-referral/referral-range-bar";
import { RewardsByStatusCard } from "@/components/admin-referral/rewards-by-status-card";
import { useReferralRange } from "@/components/admin-referral/use-referral-range";
import { QueryState } from "@/components/shared/query-state";
import { StatusNotice } from "@/components/shared/status-notice";
import { Button } from "@/components/ui/button";
import {
  useGetReferralOverviewQuery,
  useGetReferralRevenueReportQuery,
} from "@/redux/apis/admin-referral.api";
import { FileDown } from "lucide-react";
import { useState } from "react";

/** Referral funnel, reward liabilities, fraud health and program revenue. */
export default function AdminReferralOverviewPage() {
  const [range, setRange] = useReferralRange();
  const overview = useGetReferralOverviewQuery(range);
  const report = useGetReferralRevenueReportQuery(range);
  const [exporting, setExporting] = useState(false);
  const [notice, setNotice] = useState<string | null>(null);

  const loaded = overview.data && report.data;
  const isFetching = overview.isFetching || report.isFetching;

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
        <div>
          <h1 className="text-2xl font-bold text-foreground">
            Referral Program Overview
          </h1>
          <p className="max-w-3xl text-sm text-muted-foreground">
            Monitor referral conversion funnels, reward distributions,
            anti-fraud health, and platform net revenue reconciliation.
          </p>
        </div>
        <Button
          type="button"
          variant="outline"
          className="shrink-0 border-primary text-primary hover:text-primary"
          onClick={() => {
            setNotice(null);
            setExporting(true);
          }}
        >
          <FileDown aria-hidden />
          Export Report
        </Button>
      </div>

      <StatusNotice message={notice} onDismiss={() => setNotice(null)} />

      <ReferralRangeBar
        range={range}
        onChange={setRange}
        isRefreshing={isFetching}
        onRefresh={() => {
          void overview.refetch();
          void report.refetch();
        }}
      />

      <QueryState
        isLoading={!loaded && (overview.isLoading || report.isLoading)}
        isError={!loaded && (overview.isError || report.isError)}
        isEmpty={!loaded}
        onRetry={() => {
          void overview.refetch();
          void report.refetch();
        }}
        loading={<OverviewSkeleton />}
        errorMessage="Failed to load referral analytics."
        emptyMessage="No referral analytics for this period."
        className="rounded-xl border bg-card"
      >
        {overview.data && report.data && (
          <div
            aria-busy={isFetching}
            className="space-y-6 transition-opacity aria-busy:opacity-60"
          >
            <OverviewStatCards overview={overview.data} report={report.data} />
            <div className="grid gap-6 xl:grid-cols-2">
              <ReferralFunnelCard referrals={overview.data.referrals} />
              <RewardsByStatusCard
                rewards={overview.data.rewardsByStatus}
                currency={report.data.currency}
              />
            </div>
          </div>
        )}
      </QueryState>

      <ExportReportDialog
        open={exporting}
        initialRange={range}
        onClose={() => setExporting(false)}
        onDownloaded={setNotice}
      />
    </div>
  );
}
