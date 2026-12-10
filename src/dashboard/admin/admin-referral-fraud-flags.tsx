import {
  FLAG_STATUS_OPTIONS,
  RISK_LEVEL_OPTIONS,
} from "@/components/admin-referral/fraud-flag-options";
import { FraudFlagDetailDialog } from "@/components/admin-referral/fraud-flag-detail-dialog";
import { FraudFlagReviewDialog } from "@/components/admin-referral/fraud-flag-review-dialog";
import { FraudFlagsTable } from "@/components/admin-referral/fraud-flags-table";
import { LedgerFilters } from "@/components/admin-referral/ledger-filters";
import { useFraudFlagFilters } from "@/components/admin-referral/use-fraud-flag-filters";
import { PageSizePagination } from "@/components/admin-shared/page-size-pagination";
import { UserListCard } from "@/components/admin-users/user-list-card";
import { StatusNotice } from "@/components/shared/status-notice";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { useGetFraudFlagsQuery } from "@/redux/apis/admin-referral.api";
import type { T_admin_fraud_flag } from "@/types/admin-referral";
import { RefreshCw } from "lucide-react";
import { useState } from "react";

/** Referral fraud flags: inspect the evidence, then clear or confirm. */
export default function AdminReferralFraudFlagsPage() {
  const { query, search, matches, hasFilters, update, reset } =
    useFraudFlagFilters();
  const { data, isLoading, isFetching, isError, refetch } =
    useGetFraudFlagsQuery(query);
  const flags = (data?.items ?? []).filter(matches);

  const [inspecting, setInspecting] = useState<T_admin_fraud_flag | null>(null);
  const [reviewing, setReviewing] = useState<T_admin_fraud_flag | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  const review = (flag: T_admin_fraud_flag) => {
    setNotice(null);
    setInspecting(null);
    setReviewing(flag);
  };

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
        <div className="space-y-1">
          <div className="flex flex-wrap items-center gap-2">
            <h1 className="text-2xl font-bold text-foreground">
              Referral Fraud & Risk Detection
            </h1>
            {data && (
              <Badge variant="destructive">{data.total} Flags Detected</Badge>
            )}
          </div>
          <p className="max-w-3xl text-sm text-muted-foreground">
            Audit flagged referral claims, duplicate identity collisions, shared
            devices, and clear or confirm fraud holds.
          </p>
        </div>
        <Button
          type="button"
          variant="outline"
          className="shrink-0"
          disabled={isFetching}
          onClick={() => void refetch()}
        >
          <RefreshCw className={cn(isFetching && "animate-spin")} aria-hidden />
          Refresh
        </Button>
      </div>

      <StatusNotice message={notice} onDismiss={() => setNotice(null)} />

      <LedgerFilters
        search={search}
        searchLabel="Search fraud flags on this page"
        searchPlaceholder="Search user email, ref code, rule..."
        onSearch={(next) => update({ search: next, page: query.page })}
        selects={[
          {
            label: "Status",
            value: query.status,
            options: FLAG_STATUS_OPTIONS,
            onChange: (status) => update({ status }),
          },
          {
            label: "Risk Level",
            value: query.riskLevel,
            options: RISK_LEVEL_OPTIONS,
            onChange: (riskLevel) => update({ riskLevel }),
          },
        ]}
        hasFilters={hasFilters}
        onReset={reset}
      />

      <UserListCard
        isLoading={isLoading}
        isFetching={isFetching}
        isError={isError && !data}
        isEmpty={flags.length === 0}
        onRetry={refetch}
        errorMessage="Failed to load fraud flags."
        emptyMessage="No fraud flags found. All referral transactions are clean and compliant with current filter criteria."
        header={
          <div className="flex items-center gap-2 border-b px-4 py-3 sm:px-6">
            <h2 className="font-semibold text-foreground">
              Fraud Flag Audit Ledger
            </h2>
            {data && <Badge variant="secondary">{data.total} Total</Badge>}
          </div>
        }
        footer={
          data && (
            <PageSizePagination
              page={data.page}
              totalPages={data.totalPages}
              shown={data.items.length}
              total={data.total}
              limit={query.limit}
              noun="flags"
              disabled={isFetching}
              onPageChange={(page) => update({ page })}
              onLimitChange={(limit) => update({ limit })}
            />
          )
        }
      >
        <FraudFlagsTable
          flags={flags}
          onInspect={setInspecting}
          onReview={review}
        />
      </UserListCard>

      <FraudFlagDetailDialog
        flag={inspecting}
        onClose={() => setInspecting(null)}
        onReview={review}
      />
      <FraudFlagReviewDialog
        flag={reviewing}
        onClose={() => setReviewing(null)}
        onDone={setNotice}
      />
    </div>
  );
}
