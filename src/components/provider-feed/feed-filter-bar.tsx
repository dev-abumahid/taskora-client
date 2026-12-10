import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import type { T_feed_query } from "@/types/provider";
import { MapPin, RotateCcw, Search, X } from "lucide-react";
import { useEffect } from "react";
import { useForm } from "react-hook-form";
import { priceRangeOf } from "./feed-filters";
import { FeedCategorySelect } from "./feed-category-select";
import { FeedFilterDialog } from "./feed-filter-dialog";
import { FeedPricePopover } from "./feed-price-popover";

type TextFilters = { search: string; locationText: string };

type FeedFilterBarProps = {
  query: T_feed_query;
  onChange: (next: Partial<T_feed_query>) => void;
  onClearAll: () => void;
  /** Accessible name of the search form. */
  label?: string;
  /** Show the price filter (the seeker's lists have none). */
  showPrice?: boolean;
};

const plainInput =
  "h-full rounded-none border-0 bg-transparent shadow-none focus-visible:ring-0 dark:bg-transparent";

/**
 * Search, category, location and price filters. Text applies on Enter,
 * category at once, price from its popover. When the bar itself is
 * narrower than 48rem (a phone, or beside other content) the other filters
 * move into a "More Filters" dialog; this uses a container query, so it
 * follows the bar's width rather than the screen's.
 */
export function FeedFilterBar({
  query,
  onChange,
  onClearAll,
  label = "Filter the feed",
  showPrice = true,
}: FeedFilterBarProps) {
  const { register, handleSubmit, reset } = useForm<TextFilters>({
    defaultValues: {
      search: query.search ?? "",
      locationText: query.locationText ?? "",
    },
  });

  // Follow the URL, e.g. after "Clear all" or the dialog's Apply.
  useEffect(() => {
    reset({
      search: query.search ?? "",
      locationText: query.locationText ?? "",
    });
  }, [query.search, query.locationText, reset]);

  return (
    <form
      role="search"
      aria-label={label}
      onSubmit={handleSubmit((values) => onChange(values))}
      className="@container flex min-w-0 gap-2"
    >
      <div className="flex h-11 min-w-0 flex-1 items-stretch overflow-hidden rounded-xl border bg-card shadow-xs @3xl:h-12">
        <label className="relative flex min-w-0 flex-4 items-center">
          <Search
            className="pointer-events-none absolute left-3 size-4 text-muted-foreground"
            aria-hidden
          />
          <span className="sr-only">Search jobs</span>
          <Input
            type="search"
            placeholder="Search"
            enterKeyHint="search"
            className={`${plainInput} pl-9`}
            {...register("search")}
          />
        </label>

        <div className="hidden min-w-0 flex-2 border-l @3xl:block">
          <FeedCategorySelect
            value={query.categoryId}
            onChange={(categoryId) => onChange({ categoryId })}
            className="h-full rounded-none border-0 bg-transparent shadow-none data-[size=default]:h-full dark:bg-transparent"
          />
        </div>

        <label className="relative hidden min-w-0 flex-2 items-center border-l @3xl:flex">
          <MapPin
            className="pointer-events-none absolute left-3 size-4 text-muted-foreground"
            aria-hidden
          />
          <span className="sr-only">Location</span>
          <Input
            placeholder="Location"
            enterKeyHint="search"
            className={`${plainInput} pl-9`}
            {...register("locationText")}
          />
        </label>

        {showPrice && (
          <div className="hidden min-w-0 flex-2 border-l @3xl:block">
            <FeedPricePopover
              value={priceRangeOf(query)}
              onApply={([minPrice, maxPrice]) =>
                onChange({ minPrice, maxPrice })
              }
            />
          </div>
        )}

        <Button
          type="button"
          variant="ghost"
          onClick={onClearAll}
          aria-label="Clear all filters"
          className="hidden h-full rounded-none border-l px-4 @3xl:inline-flex"
        >
          <X />
        </Button>
      </div>

      {/*
        With two text fields, browsers only submit on Enter if the form has a
        submit button; this one is visually hidden.
      */}
      <button type="submit" className="sr-only">
        Search
      </button>

      {/* Small screens: other filters in a dialog, plus reset. */}
      <div className="flex gap-2 @3xl:hidden">
        <FeedFilterDialog
          query={query}
          onApply={onChange}
          onClearAll={onClearAll}
          showPrice={showPrice}
        />
        <Button
          type="button"
          variant="outline"
          size="icon-lg"
          onClick={onClearAll}
          aria-label="Clear all filters"
          className="size-11 bg-card text-muted-foreground"
        >
          <RotateCcw />
        </Button>
      </div>
    </form>
  );
}
