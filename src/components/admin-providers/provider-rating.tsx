import { Star } from "lucide-react";

/** "★ 4.5"; the API may send the rating as a string. */
export function ProviderRating({
  rating,
}: {
  rating?: number | string | null;
}) {
  const value = Number(rating) || 0;
  return (
    <span className="inline-flex items-center gap-1">
      <Star className="size-4 fill-warning text-warning" aria-hidden />
      <span>{value.toFixed(1)}</span>
      <span className="sr-only">out of 5</span>
    </span>
  );
}
