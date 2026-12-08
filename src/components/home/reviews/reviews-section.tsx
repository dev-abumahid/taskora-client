import { useGetTestimonialsQuery } from "@/redux/apis/testimonial.api";
import { PATHS } from "@/routes/paths";
import { ArrowRight } from "lucide-react";
import { Link } from "react-router";
import { AutoCarousel } from "../shared/auto-carousel";
import { CardSkeletonRow } from "../shared/card-skeleton-row";
import { QueryState } from "@/components/shared/query-state";
import { SectionContainer } from "@/components/shared/section-container";
import { SectionHeading } from "@/components/shared/section-heading";
import { ReviewCard } from "./review-card";

const CARD_WIDTH = "w-75";

function ViewAllTasksLink() {
  return (
    <Link
      to={PATHS.browseServices}
      className="group inline-flex shrink-0 items-center gap-1.5 text-sm font-bold text-primary underline-offset-4 hover:underline focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none"
    >
      View all tasks
      <ArrowRight
        className="size-4 transition-transform group-hover:translate-x-1"
        aria-hidden
      />
    </Link>
  );
}

/** Carousel of top platform testimonials. */
export function ReviewsSection() {
  const { data, isLoading, isError, refetch } = useGetTestimonialsQuery();
  const reviews = data?.data ?? [];

  return (
    <SectionContainer
      className="relative overflow-hidden bg-accent/50 lg:py-16"
      innerClassName="relative flex flex-col gap-8"
    >
      <span
        aria-hidden
        className="pointer-events-none absolute -top-25 -right-25 size-75 rounded-full bg-primary/8 lg:-top-35 lg:-right-30 lg:size-130"
      />

      <div className="relative flex flex-col gap-4 md:flex-row md:items-end md:justify-between">
        <SectionHeading
          eyebrow="Recent Tasks"
          title="See what people are "
          highlight="getting done"
          description="Real tasks posted by people in your community."
        />
        <ViewAllTasksLink />
      </div>

      <QueryState
        isLoading={isLoading}
        isError={isError}
        isEmpty={reviews.length === 0}
        onRetry={refetch}
        loading={
          <CardSkeletonRow count={4} cardClassName={`h-56.5 ${CARD_WIDTH}`} />
        }
        errorMessage="Failed to load reviews"
        emptyMessage="No customer reviews yet."
      >
        <AutoCarousel
          ariaLabel="Customer reviews"
          interval={3500}
          items={reviews}
          getKey={(review) =>
            `${review.seekerName}-${review.createdAt}-${review.rating}`
          }
          itemClassName={CARD_WIDTH}
          renderItem={(review) => <ReviewCard review={review} />}
        />
      </QueryState>
    </SectionContainer>
  );
}
