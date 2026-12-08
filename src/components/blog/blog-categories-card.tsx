import { cn } from "@/lib/utils";
import { useGetBlogsQuery } from "@/redux/apis/blog.api";
import type { LucideIcon } from "lucide-react";
import { BLOG_CATEGORIES, blogQuery, categoryLabel } from "./blog-filters";

type CategoryRowProps = {
  category: string;
  icon: LucideIcon;
  active: boolean;
  onSelect: (category: string) => void;
};

function CategoryRow({
  category,
  icon: Icon,
  active,
  onSelect,
}: CategoryRowProps) {
  // Same arguments as the article list, so picking a category is instant.
  const { data, isLoading, isError } = useGetBlogsQuery(blogQuery(category));
  const count = isLoading ? "…" : isError ? "—" : (data?.data.total ?? 0);

  return (
    <li>
      <button
        type="button"
        aria-pressed={active}
        onClick={() => onSelect(category)}
        className={cn(
          "flex w-full items-center gap-3.5 rounded-lg py-3 text-left font-semibold transition-colors hover:text-primary focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none",
          active ? "text-primary" : "text-foreground",
        )}
      >
        <span className="flex size-10.5 shrink-0 items-center justify-center rounded-xl bg-primary text-primary-foreground">
          <Icon className="size-5" aria-hidden />
        </span>
        <span>
          {categoryLabel(category)}{" "}
          <span className="font-normal text-muted-foreground">({count})</span>
        </span>
      </button>
    </li>
  );
}

type BlogCategoriesCardProps = {
  selected: string;
  onSelect: (category: string) => void;
};

/** Sidebar list of categories with their article counts. */
export function BlogCategoriesCard({
  selected,
  onSelect,
}: BlogCategoriesCardProps) {
  return (
    <nav
      aria-labelledby="blog-categories-title"
      className="rounded-[1.375rem] border bg-accent/60 px-5.5 py-6"
    >
      <h2
        id="blog-categories-title"
        className="mb-2 text-xl font-bold text-foreground"
      >
        Categories
      </h2>
      <ul className="divide-y">
        {BLOG_CATEGORIES.map(({ value, icon }) => (
          <CategoryRow
            key={value || "all"}
            category={value}
            icon={icon}
            active={value === selected}
            onSelect={onSelect}
          />
        ))}
      </ul>
    </nav>
  );
}
