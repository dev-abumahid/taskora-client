import { Skeleton } from "@/components/ui/skeleton";
import { cn } from "@/lib/utils";

type CardSkeletonRowProps = {
  count?: number;
  /** Size classes for each skeleton card, e.g. "h-50 w-70". */
  cardClassName: string;
};

/** A row of card-shaped skeletons used while a carousel loads. */
export function CardSkeletonRow({
  count = 4,
  cardClassName,
}: CardSkeletonRowProps) {
  return (
    <div className="flex gap-4 overflow-hidden px-1 py-3" aria-busy="true">
      {Array.from({ length: count }, (_, index) => (
        <Skeleton
          key={index}
          className={cn("shrink-0 rounded-2xl", cardClassName)}
        />
      ))}
    </div>
  );
}
