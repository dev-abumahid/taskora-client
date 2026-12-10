import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import type { T_feed_query } from "@/types/provider";
import { SlidersHorizontal } from "lucide-react";
import { useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { priceRangeOf, type PriceRange } from "./feed-filters";
import { FeedCategorySelect } from "./feed-category-select";
import { FeedPriceSlider } from "./feed-price-slider";

type DialogValues = {
  categoryId: string | undefined;
  locationText: string;
  price: PriceRange;
};

type FeedFilterDialogProps = {
  query: T_feed_query;
  onApply: (next: Partial<T_feed_query>) => void;
  onClearAll: () => void;
  showPrice?: boolean;
};

const toValues = (query: T_feed_query): DialogValues => ({
  categoryId: query.categoryId,
  locationText: query.locationText ?? "",
  price: priceRangeOf(query),
});

/** "More Filters" dialog used on small screens instead of the inline bar. */
export function FeedFilterDialog({
  query,
  onApply,
  onClearAll,
  showPrice = true,
}: FeedFilterDialogProps) {
  const [open, setOpen] = useState(false);
  const { control, register, handleSubmit, reset } = useForm<DialogValues>({
    defaultValues: toValues(query),
  });

  const onOpenChange = (next: boolean) => {
    if (next) reset(toValues(query));
    setOpen(next);
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger asChild>
        <Button
          variant="outline"
          size="icon-lg"
          className="size-11 shrink-0 bg-card text-primary"
          aria-label="More filters"
        >
          <SlidersHorizontal />
        </Button>
      </DialogTrigger>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>More Filters</DialogTitle>
          <DialogDescription className="sr-only">
            Filter by category, location{showPrice && " and price"}.
          </DialogDescription>
        </DialogHeader>
        <form
          id="feed-filter-dialog"
          // Portaled, but inside the filter bar's <form> in React's tree:
          // stop the submit reaching (and overriding) it.
          onSubmit={(event) => {
            event.stopPropagation();
            void handleSubmit(({ categoryId, locationText, price }) => {
              onApply({
                categoryId,
                locationText,
                ...(showPrice && { minPrice: price[0], maxPrice: price[1] }),
              });
              setOpen(false);
            })(event);
          }}
          className="space-y-5"
        >
          <div className="space-y-2">
            <span className="text-sm font-medium text-foreground">
              Category
            </span>
            <Controller
              control={control}
              name="categoryId"
              render={({ field }) => (
                <FeedCategorySelect
                  value={field.value}
                  onChange={field.onChange}
                />
              )}
            />
          </div>
          <div className="space-y-2">
            <label
              htmlFor="feed-dialog-location"
              className="text-sm font-medium text-foreground"
            >
              Location
            </label>
            <Input
              id="feed-dialog-location"
              placeholder="Search Location"
              className="h-11"
              {...register("locationText")}
            />
          </div>
          {showPrice && (
            <Controller
              control={control}
              name="price"
              render={({ field }) => (
                <FeedPriceSlider
                  value={field.value}
                  onChange={field.onChange}
                />
              )}
            />
          )}
        </form>
        <DialogFooter>
          <Button
            type="button"
            variant="ghost"
            onClick={() => {
              onClearAll();
              setOpen(false);
            }}
          >
            Clear All
          </Button>
          <Button type="submit" form="feed-filter-dialog">
            Apply
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
