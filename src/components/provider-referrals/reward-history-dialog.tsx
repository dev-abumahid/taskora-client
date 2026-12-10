import { useGetWalletRewardsQuery } from "@/redux/apis/wallet.api";
import { useState } from "react";
import { DateRangeFilter } from "./date-range-filter";
import { toBounds, type T_date_range } from "./date-range";
import { FilterSelect } from "./filter-select";
import { HistoryDialogBody } from "./history-dialog";
import { RewardItem } from "./reward-item";
import {
  ALL,
  filterParam,
  DIALOG_LIMIT,
  REWARD_STATUS_OPTIONS,
  REWARD_TYPE_OPTIONS,
} from "./wallet-filters";

/** All rewards, filtered by status, type and date, 10 per page. */
export function RewardHistoryDialogBody() {
  const [status, setStatus] = useState(ALL);
  const [rewardType, setRewardType] = useState(ALL);
  const [range, setRange] = useState<T_date_range | null>(null);
  const [page, setPage] = useState(1);
  const { data, isLoading, isFetching, isError, refetch } =
    useGetWalletRewardsQuery({
      page,
      limit: DIALOG_LIMIT,
      status: filterParam(status),
      rewardType: filterParam(rewardType),
      ...toBounds(range),
    });
  // Any filter change starts again from page 1.
  const filtered =
    <T,>(set: (value: T) => void) =>
    (value: T) => {
      set(value);
      setPage(1);
    };

  return (
    <HistoryDialogBody
      filters={
        <>
          <FilterSelect
            label="Status"
            value={status}
            options={REWARD_STATUS_OPTIONS}
            onChange={filtered(setStatus)}
          />
          <FilterSelect
            label="Reward type"
            value={rewardType}
            options={REWARD_TYPE_OPTIONS}
            onChange={filtered(setRewardType)}
          />
          <DateRangeFilter value={range} onChange={filtered(setRange)} />
        </>
      }
      isLoading={isLoading}
      isFetching={isFetching}
      isError={isError}
      isEmpty={!data?.items.length}
      onRetry={refetch}
      errorMessage="Failed to load rewards."
      emptyMessage="No records match this filter."
      page={page}
      totalPages={data?.totalPages ?? 1}
      onPageChange={setPage}
    >
      {data?.items.map((reward) => (
        <RewardItem key={reward.id} reward={reward} />
      ))}
    </HistoryDialogBody>
  );
}
