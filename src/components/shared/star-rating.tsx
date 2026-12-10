import { cn } from "cn";
import { Star } from "lucide-react";

type StarRatingProps = {
  rating: number;
  max?: number;
  className?: string;
};

/** Read-only row of stars; a star is filled when the rating reaches it. */
export function StarRating({ rating, max = 5, className }: StarRatingProps) {
  return (
    <span
      role="img"
      aria-label={`Rated ${rating.toFixed(1)} out of ${max}`}
      className={cn("inline-flex items-center gap-0.5", className)}
    >
      {Array.from({ length: max }, (_, index) => (
        <Star
          key={index}
          aria-hidden
          className={cn(
            "size-3.5 text-star",
            index < Math.round(rating) ? "fill-star" : "fill-transparent",
          )}
        />
      ))}
    </span>
  );
}
