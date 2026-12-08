import { cn } from "@/lib/utils";
import { categoryLabel } from "./blog-filters";

type BlogCategoryPillsProps = {
  categories: string[];
  selected: string;
  onSelect: (category: string) => void;
};

/** Category filter: scrolls sideways on phones, wraps on larger screens. */
export function BlogCategoryPills({
  categories,
  selected,
  onSelect,
}: BlogCategoryPillsProps) {
  return (
    <div
      role="group"
      aria-label="Filter articles by category"
      className="-mx-5 flex gap-2 overflow-x-auto px-5 pb-2 sm:-mx-6 sm:px-6 md:mx-0 md:flex-wrap md:justify-end md:gap-2.5 md:overflow-visible md:px-0 md:pb-0"
    >
      {categories.map((category) => {
        const active = category.toLowerCase() === selected.toLowerCase();
        return (
          <button
            key={category || "all"}
            type="button"
            aria-pressed={active}
            onClick={() => onSelect(category)}
            className={cn(
              "shrink-0 rounded-full border px-4 py-2.25 text-sm font-semibold whitespace-nowrap transition-colors focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none md:px-5 md:py-2.75",
              active
                ? "border-primary bg-primary text-primary-foreground shadow-md shadow-primary/30"
                : "bg-card text-foreground hover:border-primary hover:text-primary",
            )}
          >
            {categoryLabel(category)}
          </button>
        );
      })}
    </div>
  );
}
