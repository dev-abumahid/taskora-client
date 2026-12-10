import { ProviderCard } from "@/components/shared/provider-card";
import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import { useGetFavouriteProvidersInfiniteQuery } from "@/redux/apis/seeker.api";
import { PATHS } from "@/routes/paths";
import type { T_favourite_provider } from "@/types/seeker";
import type { T_feed_query } from "@/types/provider";
import { LoaderCircle } from "lucide-react";
import { FavouriteToggle } from "./favourite-toggle";

const GRID_CLASS =
  "grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 2xl:grid-cols-4";

type FavouriteProviderListProps = {
  filters: T_feed_query;
};

/** "$45 / hr", or "N/A" when the provider has no weekday rate. */
const rateOf = ({ ratePerHourWeekday: rate }: T_favourite_provider) =>
  rate ? `$${rate.toFixed(0)} / hr` : "N/A";

/** The seeker's favourite providers as cards; more load on scroll. */
export function FavouriteProviderList({ filters }: FavouriteProviderListProps) {
  const { search, categoryId, locationText } = filters;
  const {
    data,
    isLoading,
    isError,
    refetch,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetFavouriteProvidersInfiniteQuery(
    // The API filters location by `state`, as the Flutter app sent it.
    { search, categoryId, state: locationText },
    { refetchOnMountOrArgChange: true },
  );
  const providers = data?.pages.flatMap((page) => page.data.items) ?? [];
  const sentinel = useLoadMoreOnScroll({
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  });

  return (
    <QueryState
      isLoading={isLoading}
      isError={isError}
      isEmpty={providers.length === 0}
      onRetry={refetch}
      loading={
        <div className={GRID_CLASS} aria-busy="true">
          {Array.from({ length: 6 }, (_, index) => (
            <Skeleton key={index} className="h-96 rounded-xl" />
          ))}
        </div>
      }
      errorMessage="Failed to load favourites."
      emptyMessage="No favorites found."
    >
      <ul className={GRID_CLASS}>
        {providers.map((provider) => (
          <li key={provider.id}>
            <ProviderCard
              name={provider.name}
              trade={provider.categories[0] ?? "Provider"}
              rating={provider.avgRating}
              location={provider.state}
              rate={rateOf(provider)}
              jobSuccess={Math.round(provider.jobSuccessRate)}
              avatarUrl={provider.avatarUrl || undefined}
              profileTo={PATHS.seekerFavoriteProvider(provider.id)}
              action={
                <FavouriteToggle
                  providerId={provider.id}
                  providerName={provider.name}
                  isFavourite={provider.isFavourite}
                />
              }
            />
          </li>
        ))}
      </ul>
      <div ref={sentinel} aria-hidden />
      {isFetchingNextPage && (
        <div className="flex justify-center py-4" role="status">
          <LoaderCircle
            className="size-6 animate-spin text-primary"
            aria-hidden
          />
          <span className="sr-only">Loading more favourites</span>
        </div>
      )}
    </QueryState>
  );
}
