import { FeedFilterBar } from "@/components/provider-feed/feed-filter-bar";
import { useFeedFilters } from "@/components/provider-feed/use-feed-filters";
import { RequestList } from "@/components/seeker-requests/request-list";

/** Services the seeker posted that are currently open for bidding. */
export default function SeekerActiveBiddingPage() {
  const { query, setQuery, clearAll } = useFeedFilters();

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <h1 className="text-2xl font-bold text-foreground">Active Bidding</h1>
      <div className="flex flex-col gap-4">
        <FeedFilterBar
          query={query}
          onChange={setQuery}
          onClearAll={clearAll}
          label="Filter active biddings"
          showPrice={false}
        />
        <RequestList
          status="bidding"
          filters={query}
          emptyMessage="No active biddings found."
        />
      </div>
    </div>
  );
}
