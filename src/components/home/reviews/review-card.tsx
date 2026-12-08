import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { formatTimeAgo } from "@/lib/format";
import { PATHS } from "@/routes/paths";
import type { T_testimonial } from "@/types/testimonial";
import { BadgeCheck, Clock, Quote, Star } from "lucide-react";
import { Link } from "react-router";

type ReviewCardProps = {
  review: T_testimonial;
};

/** Customer testimonial: avatar, name, quote, age and star rating. */
export function ReviewCard({ review }: ReviewCardProps) {
  const name = review.seekerName || "Customer";

  return (
    <Link
      to={PATHS.browseServices}
      className="flex h-56.5 flex-col gap-3 rounded-xl border bg-card px-4 py-3.5 shadow-md shadow-primary/5 transition-all duration-200 hover:-translate-y-1 hover:border-primary/30 hover:shadow-lg hover:shadow-primary/10 focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none"
    >
      <span className="flex items-center gap-3">
        <Avatar className="size-9 border-2 border-card shadow-sm">
          <AvatarImage src={review.seekerAvatarUrl ?? undefined} alt="" />
          <AvatarFallback className="bg-linear-to-br from-primary/30 to-primary/50 text-sm font-bold text-primary-foreground">
            {name.charAt(0).toUpperCase()}
          </AvatarFallback>
        </Avatar>
        <span className="flex min-w-0 flex-1 flex-col">
          <span className="truncate text-sm font-bold text-foreground">
            {name}
          </span>
          <span className="flex items-center gap-1 text-[0.7rem] font-medium text-muted-foreground">
            <BadgeCheck className="size-3 text-primary" aria-hidden />
            Verified Customer
          </span>
        </span>
        <span className="flex size-8 shrink-0 items-center justify-center rounded-full bg-accent text-primary">
          <Quote className="size-4" aria-hidden />
        </span>
      </span>

      <span className="line-clamp-4 text-sm leading-relaxed text-muted-foreground">
        {review.comment}
      </span>

      <span className="mt-auto flex items-center justify-between gap-2">
        <span className="flex items-center gap-1 text-[0.7rem] text-muted-foreground">
          <Clock className="size-3.5 text-primary" aria-hidden />
          {formatTimeAgo(review.createdAt)}
        </span>
        <span
          className="flex items-center gap-1 rounded-full border bg-card px-2.5 py-1 text-xs font-bold text-foreground shadow-sm"
          aria-label={`Rated ${review.rating} out of 5`}
        >
          <Star className="size-3.5 fill-star text-star" aria-hidden />
          {review.rating.toFixed(1)}
        </span>
      </span>
    </Link>
  );
}
