import type { CountTab } from "@/components/provider-jobs/count-tabs";
import type { T_bid_status } from "@/types/provider";

export const BID_TABS: CountTab<T_bid_status>[] = [
  { value: "bidding", label: "Bidding" },
  { value: "accepted", label: "Accepted" },
  { value: "declined", label: "Declined" },
];
