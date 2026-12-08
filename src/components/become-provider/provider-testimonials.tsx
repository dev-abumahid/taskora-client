import { AutoCarousel } from "@/components/home/shared/auto-carousel";
import { SectionHeading } from "@/components/shared/section-heading";
import { BadgeCheck, Star } from "lucide-react";
import { PROVIDER_REVIEWS, type ProviderReview } from "./become-provider-data";

function ReviewCard({ name, role, quote }: ProviderReview) {
  return (
    <figure className="relative flex h-full flex-col gap-3 overflow-hidden rounded-[1.25rem] border bg-card px-5 pt-4 pb-3.5 shadow-md shadow-foreground/5">
      <span
        aria-hidden
        className="absolute -top-6 right-3 font-heading text-[6rem] leading-none text-primary/10"
      >
        “
      </span>
      <figcaption className="relative flex items-center gap-3">
        <span className="flex size-11 shrink-0 items-center justify-center rounded-full bg-linear-to-br from-brand-deep to-brand-deep-end font-heading text-lg font-bold text-brand-deep-foreground">
          {name.charAt(0)}
        </span>
        <span className="flex flex-col items-start gap-0.5">
          <span className="font-heading font-bold text-foreground">{name}</span>
          <span className="rounded-full bg-accent px-2 py-0.5 text-xs font-semibold text-primary">
            {role}
          </span>
        </span>
      </figcaption>
      <span className="flex gap-0.5 text-star" aria-label="5 out of 5 stars">
        {Array.from({ length: 5 }, (_, index) => (
          <Star key={index} className="size-4 fill-current" aria-hidden />
        ))}
      </span>
      <blockquote className="relative text-[0.95rem] leading-relaxed text-foreground/80">
        {quote}
      </blockquote>
      <span className="mt-auto flex items-center gap-1.5 text-xs font-semibold text-success">
        <BadgeCheck className="size-4" aria-hidden />
        Verified provider
      </span>
    </figure>
  );
}

/** "What Providers Are Saying": auto-advancing review cards. */
export function ProviderTestimonials() {
  return (
    <section className="px-4 pt-11 sm:px-6 lg:px-12 lg:pt-21">
      <div className="mx-auto flex max-w-320 flex-col gap-7 lg:gap-10">
        <SectionHeading
          eyebrow="Testimonials"
          title="What Providers "
          highlight="Are Saying"
          description="Real stories from providers who are growing with Taskora."
          align="center"
        />
        <AutoCarousel
          items={PROVIDER_REVIEWS}
          getKey={(review) => review.name}
          renderItem={(review) => <ReviewCard {...review} />}
          itemClassName="w-[85%] sm:w-80 lg:w-90"
          ariaLabel="Provider reviews"
        />
      </div>
    </section>
  );
}
