import { BidTabs } from "@/components/provider-bids/bid-tabs";
import { BID_TABS } from "@/components/provider-bids/bid-status";
import { FeedFilterBar } from "@/components/provider-feed/feed-filter-bar";
import { useFeedFilters } from "@/components/provider-feed/use-feed-filters";
import { RequireAuth } from "@/components/shared/require-auth";
import { useTabParam } from "@/hooks/use-tab-param";

const BID_STATUSES = BID_TABS.map((tab) => tab.value);

function ProviderMyBids() {
  const [status, setStatus] = useTabParam(BID_STATUSES, "bidding");
  const { query, setQuery, clearAll } = useFeedFilters();

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <h1 className="text-2xl font-bold text-foreground">My Bids</h1>
      <BidTabs
        status={status}
        onStatusChange={setStatus}
        filters={query}
        filterBar={
          <FeedFilterBar
            query={query}
            onChange={setQuery}
            onClearAll={clearAll}
          />
        }
      />
    </div>
  );
}

/** The provider's bids, split into Bidding / Accepted / Declined tabs. */
export default function ProviderMyBidPage() {
  return (
    <RequireAuth>
      <ProviderMyBids />
    </RequireAuth>
  );
}
