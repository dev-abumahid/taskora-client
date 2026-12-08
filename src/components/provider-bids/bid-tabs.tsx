import { CountTabs } from "@/components/provider-jobs/count-tabs";
import { useGetMyBidCountsQuery } from "@/redux/apis/bid.api";
import type { T_bid_status, T_feed_query } from "@/types/provider";
import type { ReactNode } from "react";
import { BidList } from "./bid-list";
import { BID_TABS } from "./bid-status";

type BidTabsProps = {
  status: T_bid_status;
  onStatusChange: (status: T_bid_status) => void;
  filters: T_feed_query;
  /** Filter bar, shown beside the tabs and shared by all three. */
  filterBar: ReactNode;
};

/** Bidding / Accepted / Declined tabs, each with its bid count. */
export function BidTabs({
  status,
  onStatusChange,
  filters,
  filterBar,
}: BidTabsProps) {
  const { data } = useGetMyBidCountsQuery();

  return (
    <CountTabs
      tabs={BID_TABS}
      value={status}
      onValueChange={onStatusChange}
      counts={data?.data}
      toolbar={filterBar}
      renderTab={(tab) => <BidList status={tab} filters={filters} />}
    />
  );
}
