import { ImageWithFallback } from "@/components/shared/image-with-fallback";
import { cn } from "@/lib/utils";
import { PATHS } from "@/routes/paths";
import type { T_global_category } from "@/types/category";
import { Wrench } from "lucide-react";
import { Link } from "react-router";

type CategoryCardProps = {
  category: T_global_category;
  /** `compact` is the smaller grid tile used on the Categories page. */
  size?: "default" | "compact";
  className?: string;
};

/** Banner image with a round category icon overlapping its bottom edge. */
export function CategoryCard({
  category,
  size = "default",
  className,
}: CategoryCardProps) {
  const name = category.name.trim() || "Category";
  const compact = size === "compact";

  return (
    <Link
      to={PATHS.categoryDetails(category.id)}
      className={cn(
        "flex flex-col overflow-hidden rounded-lg border bg-card shadow-md shadow-primary/5 transition-colors duration-200 hover:border-primary focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none",
        compact ? "h-41.25" : "h-53.5",
        className,
      )}
    >
      <span className="relative min-h-0 flex-1">
        <ImageWithFallback
          src={category.banner_url ?? undefined}
          alt=""
          className="size-full object-cover"
          fallback={<Wrench className={compact ? "size-6" : "size-6.5"} />}
        />
        <span
          className={cn(
            "absolute flex items-center justify-center overflow-hidden rounded-full bg-card p-1 shadow-sm",
            compact
              ? "-bottom-2.5 left-2 size-6"
              : "-bottom-3.5 left-2.5 size-7",
          )}
        >
          <ImageWithFallback
            src={category.icon_url ?? undefined}
            alt=""
            className="size-3.5 bg-transparent object-contain"
            fallback={<Wrench className="size-3.5" />}
          />
        </span>
      </span>
      <span
        className={cn(
          "truncate font-bold text-foreground",
          compact ? "px-2.5 pt-3 pb-2.5 text-sm" : "px-3 pt-3.5 pb-3 text-base",
        )}
      >
        {name}
      </span>
    </Link>
  );
}
