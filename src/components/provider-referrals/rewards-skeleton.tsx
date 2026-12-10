import { Skeleton } from "@/components/ui/skeleton";

/** Placeholder while the referral summary loads. */
export function RewardsSkeleton() {
  return (
    <div className="flex flex-col gap-4" aria-busy="true">
      <span className="sr-only">Loading rewards &amp; wallet data...</span>
      <Skeleton className="h-40 rounded-xl" />
      <Skeleton className="h-64 rounded-xl" />
      <Skeleton className="h-12 rounded-xl" />
      <Skeleton className="h-56 rounded-xl" />
    </div>
  );
}
