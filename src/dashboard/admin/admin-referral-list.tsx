import { ReferralDetailDialog } from "@/components/admin-referral/referral-detail-dialog";
import { LedgerFilters } from "@/components/admin-referral/ledger-filters";
import {
  PROGRAM_OPTIONS,
  REFERRAL_STATUS_OPTIONS,
} from "@/components/admin-referral/referral-options";
import { ReferralsTable } from "@/components/admin-referral/referrals-table";
import { useReferralListFilters } from "@/components/admin-referral/use-referral-list-filters";
import { PageSizePagination } from "@/components/admin-shared/page-size-pagination";
import { UserListCard } from "@/components/admin-users/user-list-card";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { useGetAdminReferralsQuery } from "@/redux/apis/admin-referral.api";
import type { T_admin_referral } from "@/types/admin-referral";
import { RefreshCw } from "lucide-react";
import { useState } from "react";

/** The referral ledger: every inviter → invitee connection. */
export default function AdminReferralListPage() {
  const { query, range, hasFilters, update, reset } = useReferralListFilters();
  const { data, isLoading, isFetching, isError, refetch } =
    useGetAdminReferralsQuery(query);
  const referrals = data?.items ?? [];
  const [viewing, setViewing] = useState<T_admin_referral | null>(null);

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
        <div>
          <h1 className="text-2xl font-bold text-foreground">
            Referral Ledger
          </h1>
          <p className="text-sm text-muted-foreground">
            Every referral connection between an inviter and a new user.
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

      <LedgerFilters
        search={query.search ?? ""}
        searchLabel="Search referrals"
        searchPlaceholder="Search user, email, ref code..."
        onSearch={(search) => update({ search })}
        selects={[
          {
            label: "Program",
            value: query.program,
            options: PROGRAM_OPTIONS,
            onChange: (program) => update({ program }),
          },
          {
            label: "Status",
            value: query.status,
            options: REFERRAL_STATUS_OPTIONS,
            onChange: (status) => update({ status }),
          },
        ]}
        range={range}
        onRange={(next) => update({ range: next })}
        hasFilters={hasFilters}
        onReset={reset}
      />

      <UserListCard
        isLoading={isLoading}
        isFetching={isFetching}
        isError={isError && !data}
        isEmpty={referrals.length === 0}
        onRetry={refetch}
        errorMessage="We couldn't load the referrals."
        emptyMessage={
          hasFilters
            ? "No referral connection records match the selected filters."
            : "No referral records found."
        }
        header={
          <div className="flex items-center gap-2 border-b px-4 py-3 sm:px-6">
            <h2 className="font-semibold text-foreground">
              All Referrals Ledger
            </h2>
            {data && <Badge variant="secondary">{data.total} Total</Badge>}
          </div>
        }
        footer={
          data && (
            <PageSizePagination
              page={data.page}
              totalPages={data.totalPages}
              shown={referrals.length}
              total={data.total}
              limit={query.limit}
              noun="referrals"
              disabled={isFetching}
              onPageChange={(page) => update({ page })}
              onLimitChange={(limit) => update({ limit })}
            />
          )
        }
      >
        <ReferralsTable referrals={referrals} onView={setViewing} />
      </UserListCard>

      <ReferralDetailDialog
        referral={viewing}
        onClose={() => setViewing(null)}
      />
    </div>
  );
}
