import { Skeleton } from "@/components/ui/skeleton";

/** Placeholder while the article loads. */
export function ArticleSkeleton() {
  return (
    <div aria-busy="true" aria-label="Loading article">
      <div className="bg-accent/40 px-5 py-7 sm:px-10 sm:py-11">
        <div className="mx-auto grid max-w-176 gap-7 lg:max-w-280 lg:grid-cols-[11fr_10fr] lg:items-center">
          <div className="space-y-4">
            <Skeleton className="h-4 w-32" />
            <Skeleton className="h-12 w-full" />
            <Skeleton className="h-12 w-3/4" />
            <Skeleton className="h-5 w-full" />
            <Skeleton className="h-4 w-48" />
          </div>
          <Skeleton className="aspect-[1.95] w-full rounded-[1.25rem] lg:aspect-[1.55]" />
        </div>
      </div>
      <div className="mx-auto max-w-176 space-y-3 px-5 py-10">
        {Array.from({ length: 6 }, (_, index) => (
          <Skeleton key={index} className="h-4 w-full" />
        ))}
      </div>
    </div>
  );
}
