import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import {
  FEATURED_CATEGORY_QUERY,
  useGetAllPublicCategoryQuery,
} from "@/redux/apis/category.api";
import { PATHS } from "@/routes/paths";
import { ArrowRight } from "lucide-react";
import { Link } from "react-router";
import { AutoCarousel } from "../shared/auto-carousel";
import { CardSkeletonRow } from "../shared/card-skeleton-row";
import { QueryState } from "@/components/shared/query-state";
import { SectionContainer } from "@/components/shared/section-container";
import { SectionHeading } from "@/components/shared/section-heading";
import { CategoryCard } from "@/components/shared/category-card";

const CARD_WIDTH = "w-52.5";

function ExploreCategoriesButton({ className }: { className?: string }) {
  return (
    <Button
      asChild
      variant="outline"
      className={cn(
        "h-10 border-primary px-5 text-xs font-bold text-primary hover:bg-primary/10 hover:text-primary dark:border-primary",
        className,
      )}
    >
      <Link to={PATHS.categories}>
        Explore all categories
        <ArrowRight data-icon="inline-end" />
      </Link>
    </Button>
  );
}

/** Auto-scrolling carousel of featured service categories. */
export function CategoriesSection() {
  const { data, isLoading, isError, refetch } = useGetAllPublicCategoryQuery(
    FEATURED_CATEGORY_QUERY,
  );
  const categories = data?.data ?? [];

  return (
    <SectionContainer className="lg:py-12" innerClassName="flex flex-col gap-8">
      <div className="flex items-end justify-between gap-4">
        <SectionHeading
          eyebrow="Browse Services"
          title="Popular "
          highlight="Categories"
          description="Find help across dozens of service categories"
        />
        <ExploreCategoriesButton className="hidden md:inline-flex" />
      </div>

      <QueryState
        isLoading={isLoading}
        isError={isError}
        isEmpty={categories.length === 0}
        onRetry={refetch}
        loading={<CardSkeletonRow cardClassName={`h-53.5 ${CARD_WIDTH}`} />}
        errorMessage="Failed to load categories"
        emptyMessage="No categories available yet."
      >
        <AutoCarousel
          ariaLabel="Popular categories"
          items={categories}
          getKey={(category) => category.id}
          itemClassName={CARD_WIDTH}
          renderItem={(category) => <CategoryCard category={category} />}
        />
      </QueryState>

      <ExploreCategoriesButton className="w-full md:hidden" />
    </SectionContainer>
  );
}
