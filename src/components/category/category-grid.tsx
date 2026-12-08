import { CategoryCard } from "@/components/shared/category-card";
import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { ALL_CATEGORY_QUERY, useGetAllPublicCategoryQuery } from "@/redux/apis/category.api";

const GRID_CLASS = "grid grid-cols-2 gap-4 sm:grid-cols-3 lg:grid-cols-5";

/** Every category as a responsive grid of compact cards. */
export function CategoryGrid() {
  const { data, isLoading, isError, refetch } = useGetAllPublicCategoryQuery(ALL_CATEGORY_QUERY);
  const categories = data?.data ?? [];

  return (
    <QueryState
      isLoading={isLoading}
      isError={isError}
      isEmpty={categories.length === 0}
      onRetry={refetch}
      loading={
        <div className={GRID_CLASS} aria-busy="true">
          {Array.from({ length: 10 }, (_, index) => (
            <Skeleton key={index} className="h-41.25 rounded-lg" />
          ))}
        </div>
      }
      errorMessage="Failed to load categories"
      emptyMessage="No categories available"
    >
      <ul className={GRID_CLASS}>
        {categories.map((category) => (
          <li key={category.id}>
            <CategoryCard category={category} size="compact" />
          </li>
        ))}
      </ul>
      <p className="text-center text-sm font-medium text-muted-foreground">
        Showing all {categories.length} categories
      </p>
    </QueryState>
  );
}
