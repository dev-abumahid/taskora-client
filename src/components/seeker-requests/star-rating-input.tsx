import { cn } from "cn";
import { Star } from "lucide-react";

type StarRatingInputProps = {
  value: number;
  onChange: (value: number) => void;
  max?: number;
};

/** Pick a rating from 1 to `max` (CustomStarRating in Flutter). */
export function StarRatingInput({
  value,
  onChange,
  max = 5,
}: StarRatingInputProps) {
  return (
    <div role="radiogroup" aria-label="Your rating" className="flex gap-1">
      {Array.from({ length: max }, (_, index) => {
        const star = index + 1;
        return (
          <button
            key={star}
            type="button"
            role="radio"
            aria-checked={value === star}
            aria-label={`${star} star${star > 1 ? "s" : ""}`}
            onClick={() => onChange(star)}
            className="rounded-sm p-0.5 outline-none focus-visible:ring-2 focus-visible:ring-ring/50"
          >
            <Star
              aria-hidden
              className={cn(
                "size-6 text-star",
                star <= value ? "fill-star" : "fill-transparent",
              )}
            />
          </button>
        );
      })}
    </div>
  );
}
