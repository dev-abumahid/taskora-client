import { LedgerFilters } from "@/components/admin-referral/ledger-filters";
import { PROGRAM_OPTIONS } from "@/components/admin-referral/referral-options";
import {
  RewardActionDialog,
  type T_reward_action_target,
} from "@/components/admin-referral/reward-action-dialog";
import { RewardDetailDialog } from "@/components/admin-referral/reward-detail-dialog";
import {
  REWARD_STATUS_OPTIONS,
  REWARD_TYPE_OPTIONS,
} from "@/components/admin-referral/reward-options";
import { RewardsTable } from "@/components/admin-referral/rewards-table";
import { useRewardFilters } from "@/components/admin-referral/use-reward-filters";
import {
  WalletAdjustmentDialog,
  type T_wallet_dialog_target,
} from "@/components/admin-referral/wallet-adjustment-dialog";
import { rewardOwner } from "@/components/admin-referral/wallet-adjustment-values";
import { PageSizePagination } from "@/components/admin-shared/page-size-pagination";
import { UserListCard } from "@/components/admin-users/user-list-card";
import { StatusNotice } from "@/components/shared/status-notice";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { useGetAdminRewardsQuery } from "@/redux/apis/admin-referral.api";
import { RefreshCw, WalletCards } from "lucide-react";
import { useState } from "react";

/** Every referral reward and cashback, with review actions. */
export default function AdminReferralRewardsPage() {
  const { query, search, range, matches, hasFilters, update, reset } =
    useRewardFilters();
  const { data, isLoading, isFetching, isError, refetch } =
    useGetAdminRewardsQuery(query);
  const rewards = (data?.items ?? []).filter(matches);

  const [viewingId, setViewingId] = useState<string | null>(null);
  const [acting, setActing] = useState<T_reward_action_target | null>(null);
  const [wallet, setWallet] = useState<T_wallet_dialog_target | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
        <div>
          <h1 className="text-2xl font-bold text-foreground">
            Referral Rewards
          </h1>
          <p className="text-sm text-muted-foreground">
            Review, hold, approve or reject referral rewards and cashback.
          </p>
        </div>
        <div className="flex shrink-0 flex-wrap gap-2">
          <Button
            type="button"
            variant="outline"
            disabled={isFetching}
            onClick={() => void refetch()}
          >
            <RefreshCw
              className={cn(isFetching && "animate-spin")}
              aria-hidden
            />
            Refresh
          </Button>
          <Button
            type="button"
            onClick={() => {
              setNotice(null);
              setWallet({ user: null });
            }}
          >
            <WalletCards aria-hidden />
            Adjust Wallet
          </Button>
        </div>
      </div>

      <StatusNotice message={notice} onDismiss={() => setNotice(null)} />

      <LedgerFilters
        search={search}
        searchLabel="Search rewards on this page"
        searchPlaceholder="Search user email, ref code..."
        onSearch={(next) => update({ search: next, page: query.page })}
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
            options: REWARD_STATUS_OPTIONS,
            onChange: (status) => update({ status }),
          },
          {
            label: "Reward Type",
            value: query.rewardType,
            options: REWARD_TYPE_OPTIONS,
            onChange: (rewardType) => update({ rewardType }),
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
        isEmpty={rewards.length === 0}
        onRetry={refetch}
        errorMessage="Failed to load rewards."
        emptyMessage={
          hasFilters
            ? "No reward records matched your active filter criteria."
            : "No referral rewards found."
        }
        header={
          <div className="flex items-center gap-2 border-b px-4 py-3 sm:px-6">
            <h2 className="font-semibold text-foreground">
              All Rewards Ledger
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
              noun="rewards"
              disabled={isFetching}
              onPageChange={(page) => update({ page })}
              onLimitChange={(limit) => update({ limit })}
            />
          )
        }
      >
        <RewardsTable
          rewards={rewards}
          onView={(reward) => setViewingId(reward.id)}
          onAction={(reward, action) => {
            setNotice(null);
            setActing({ reward, action });
          }}
          onAdjustWallet={(reward) => {
            setNotice(null);
            setWallet({ user: rewardOwner(reward) });
          }}
        />
      </UserListCard>

      <RewardDetailDialog
        rewardId={viewingId}
        onClose={() => setViewingId(null)}
      />
      <RewardActionDialog
        target={acting}
        onClose={() => setActing(null)}
        onDone={setNotice}
      />
      <WalletAdjustmentDialog
        target={wallet}
        onClose={() => setWallet(null)}
        onDone={setNotice}
      />
    </div>
  );
}
