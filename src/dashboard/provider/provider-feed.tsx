import { FeedFilterBar } from "@/components/provider-feed/feed-filter-bar";
import { FeedList } from "@/components/provider-feed/feed-list";
import { useFeedFilters } from "@/components/provider-feed/use-feed-filters";
import { RequireAuth } from "@/components/shared/require-auth";

function ProviderFeed() {
  const { query, setQuery, clearAll } = useFeedFilters();

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <h1 className="text-2xl font-bold text-foreground">Service Feed</h1>
      <FeedFilterBar query={query} onChange={setQuery} onClearAll={clearAll} />
      <FeedList query={query} />
    </div>
  );
}

/** Service Feed: open jobs a provider can bid on (needs a signed-in user). */
export default function ProviderFeedPage() {
  return (
    <RequireAuth>
      <ProviderFeed />
    </RequireAuth>
  );
}
