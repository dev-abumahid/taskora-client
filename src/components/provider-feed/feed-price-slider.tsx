import { Slider } from "@/components/ui/slider";
import { formatCurrency } from "@/lib/format";
import { PRICE_BOUNDS, type PriceRange } from "./feed-filters";

type FeedPriceSliderProps = {
  value: PriceRange;
  onChange: (value: PriceRange) => void;
  label?: string;
};

/** Two-handle AUD budget range. */
export function FeedPriceSlider({
  value,
  onChange,
  label,
}: FeedPriceSliderProps) {
  return (
    <div className="space-y-4">
      <div className="flex items-center justify-between gap-2 text-sm">
        <span className="font-medium text-foreground">
          {label ?? "Price Range"}
        </span>
        <span className="text-muted-foreground tabular-nums">
          {formatCurrency(value[0])} – {formatCurrency(value[1])}
        </span>
      </div>
      <Slider
        min={PRICE_BOUNDS.min}
        max={PRICE_BOUNDS.max}
        step={1}
        minStepsBetweenThumbs={1}
        value={value}
        onValueChange={(next) => onChange([next[0], next[1]])}
        aria-label={label ?? "Price range"}
      />
      <div className="flex justify-between text-xs text-muted-foreground">
        <span>{formatCurrency(PRICE_BOUNDS.min)}</span>
        <span>{formatCurrency(PRICE_BOUNDS.max)}</span>
      </div>
    </div>
  );
}
