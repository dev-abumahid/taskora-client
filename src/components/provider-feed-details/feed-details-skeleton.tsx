import { Skeleton } from "@/components/ui/skeleton";

export function FeedDetailsSkeleton() {
  return (
    <div
      className="flex flex-col gap-6 rounded-xl border bg-card p-4 sm:p-6 lg:flex-row"
      aria-busy="true"
    >
      <div className="flex flex-1 flex-col gap-4">
        <Skeleton className="h-6 w-24" />
        <Skeleton className="h-7 w-2/3" />
        <Skeleton className="h-4 w-1/2" />
        <Skeleton className="h-32 w-full" />
      </div>
      <Skeleton className="h-80 w-full lg:w-80" />
    </div>
  );
}
