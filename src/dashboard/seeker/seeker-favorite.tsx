import { FeedFilterBar } from "@/components/provider-feed/feed-filter-bar";
import { useFeedFilters } from "@/components/provider-feed/use-feed-filters";
import { FavouriteProviderList } from "@/components/seeker-favorites/favourite-provider-list";

/** Providers the seeker saved, with search, category and location filters. */
export default function SeekerFavoritePage() {
  const { query, setQuery, clearAll } = useFeedFilters();

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <h1 className="text-2xl font-bold text-foreground">Favourites</h1>
      <FeedFilterBar
        query={query}
        onChange={setQuery}
        onClearAll={clearAll}
        label="Filter favourite providers"
        showPrice={false}
      />
      <FavouriteProviderList filters={query} />
    </div>
  );
}
