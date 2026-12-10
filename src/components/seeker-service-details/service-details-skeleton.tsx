import { Skeleton } from "@/components/ui/skeleton";

export function ServiceDetailsSkeleton() {
  return (
    <div
      className="flex flex-col gap-6 rounded-xl border bg-card p-4 sm:p-6"
      aria-busy="true"
    >
      <Skeleton className="h-12 w-full" />
      <Skeleton className="h-6 w-24 rounded-full" />
      <Skeleton className="h-7 w-2/3" />
      <Skeleton className="h-5 w-1/2" />
      <Skeleton className="h-24 w-full" />
      <Skeleton className="h-11 w-full lg:ml-auto lg:w-45" />
    </div>
  );
}
