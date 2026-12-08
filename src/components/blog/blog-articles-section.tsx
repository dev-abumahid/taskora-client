import { BlogCard } from "@/components/shared/blog-card";
import { QueryState } from "@/components/shared/query-state";
import { SectionHeading } from "@/components/shared/section-heading";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetBlogsQuery } from "@/redux/apis/blog.api";
import { BlogAppPromoCard } from "./blog-app-promo-card";
import { BlogCategoriesCard } from "./blog-categories-card";
import { BlogCategoryPills } from "./blog-category-pills";
import { BLOG_CATEGORIES, blogQuery, type BlogFilters } from "./blog-filters";
import { BlogPagination } from "./blog-pagination";
import { FeaturedArticleCard } from "./featured-article-card";

type BlogArticlesSectionProps = {
  filters: BlogFilters;
  onChange: (next: Partial<BlogFilters>) => void;
};

function ArticlesSkeleton() {
  return (
    <div className="flex flex-col gap-5" aria-busy="true">
      <Skeleton className="h-55 rounded-[1.25rem] sm:h-85" />
      <div className="grid gap-5 sm:grid-cols-2 xl:grid-cols-3">
        {Array.from({ length: 3 }, (_, index) => (
          <Skeleton key={index} className="h-100 rounded-xl" />
        ))}
      </div>
    </div>
  );
}

/** "Latest Articles": category filter, article list, pagination and sidebar. */
export function BlogArticlesSection({
  filters,
  onChange,
}: BlogArticlesSectionProps) {
  const { data, isFetching, isError, refetch } = useGetBlogsQuery(
    blogQuery(filters.category, filters.page, filters.search),
  );
  const result = data?.data;
  const [featured, ...rest] = result?.items ?? [];

  // Fixed categories, plus the selected one and any new ones the API returns.
  const categories = [
    ...new Set([
      ...BLOG_CATEGORIES.map((category) => category.value),
      filters.category,
      ...(result?.items.map((article) => article.category) ?? []),
    ]),
  ];

  const selectCategory = (category: string) =>
    onChange({ category: category.trim() });

  return (
    <section className="px-5 pt-11 sm:px-6 lg:px-12 lg:pt-18">
      <div className="mx-auto flex max-w-300 flex-col gap-6 lg:gap-8">
        <div className="flex flex-col gap-4.5 md:flex-row md:items-end md:justify-between md:gap-6">
          <SectionHeading
            eyebrow="From the Blog"
            title="Latest "
            highlight="Articles"
          />
          <BlogCategoryPills
            categories={categories}
            selected={filters.category}
            onSelect={selectCategory}
          />
        </div>

        {filters.search && (
          <p className="text-sm text-muted-foreground" aria-live="polite">
            Showing results for{" "}
            <span className="font-semibold text-foreground">
              “{filters.search}”
            </span>{" "}
            ·{" "}
            <button
              type="button"
              onClick={() => onChange({ search: "" })}
              className="font-semibold text-primary hover:underline"
            >
              Clear search
            </button>
          </p>
        )}

        <div className="grid gap-7 lg:grid-cols-[minmax(0,1fr)_20.625rem] lg:gap-8">
          <div className="flex min-w-0 flex-col gap-7">
            <QueryState
              isLoading={isFetching}
              isError={isError}
              isEmpty={!featured}
              onRetry={refetch}
              loading={<ArticlesSkeleton />}
              errorMessage="Could not load articles. Please try again."
              emptyMessage="No matching articles."
            >
              {featured && (
                <div className="flex flex-col gap-5">
                  <FeaturedArticleCard article={featured} />
                  {rest.length > 0 && (
                    <ul className="grid gap-5 sm:grid-cols-2 xl:grid-cols-3">
                      {rest.map((article) => (
                        <li key={article.id}>
                          <BlogCard article={article} />
                        </li>
                      ))}
                    </ul>
                  )}
                </div>
              )}
            </QueryState>

            {result && !isFetching && (
              <BlogPagination
                page={result.page}
                totalPages={result.totalPages}
                onPage={(page) => onChange({ page })}
              />
            )}
          </div>

          <div className="flex flex-col gap-5">
            <BlogCategoriesCard
              selected={filters.category}
              onSelect={selectCategory}
            />
            <BlogAppPromoCard />
          </div>
        </div>
      </div>
    </section>
  );
}
