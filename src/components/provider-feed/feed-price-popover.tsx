import { Button } from "@/components/ui/button";
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@/components/ui/popover";
import { formatCurrency } from "@/lib/format";
import { ChevronDown } from "lucide-react";
import { useState } from "react";
import { Controller, useForm } from "react-hook-form";
import type { PriceRange } from "./feed-filters";
import { FeedPriceSlider } from "./feed-price-slider";

type FeedPricePopoverProps = {
  value: PriceRange;
  onApply: (value: PriceRange) => void;
};

/** "Price: $30 – $3,000" button that opens the slider with Cancel / Apply. */
export function FeedPricePopover({ value, onApply }: FeedPricePopoverProps) {
  const [open, setOpen] = useState(false);
  const { control, handleSubmit, reset } = useForm<{ price: PriceRange }>({
    values: { price: value },
  });

  const onOpenChange = (next: boolean) => {
    // Opening again starts from the applied range, not a cancelled draft.
    if (next) reset({ price: value });
    setOpen(next);
  };

  return (
    <Popover open={open} onOpenChange={onOpenChange}>
      <PopoverTrigger asChild>
        <button
          type="button"
          className="flex h-full w-full items-center justify-between gap-2 px-3 text-left text-sm text-muted-foreground hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none"
        >
          <span className="truncate">
            Price: {formatCurrency(value[0])} – {formatCurrency(value[1])}
          </span>
          <ChevronDown
            className="size-4 shrink-0 transition-transform data-[open=true]:rotate-180"
            data-open={open}
            aria-hidden
          />
        </button>
      </PopoverTrigger>
      <PopoverContent align="end" className="w-80">
        <form
          // Rendered in a portal but still inside the filter bar's <form> in
          // React's tree: stop the submit reaching (and overriding) it.
          onSubmit={(event) => {
            event.stopPropagation();
            void handleSubmit(({ price }) => {
              onApply(price);
              setOpen(false);
            })(event);
          }}
          className="space-y-5"
        >
          <Controller
            control={control}
            name="price"
            render={({ field }) => (
              <FeedPriceSlider value={field.value} onChange={field.onChange} />
            )}
          />
          <div className="flex justify-end gap-2">
            <Button
              type="button"
              variant="ghost"
              onClick={() => setOpen(false)}
            >
              Cancel
            </Button>
            <Button type="submit">Apply</Button>
          </div>
        </form>
      </PopoverContent>
    </Popover>
  );
}
