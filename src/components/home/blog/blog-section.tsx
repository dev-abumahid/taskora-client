import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { cn } from "@/lib/utils";
import { useGetBlogsQuery } from "@/redux/apis/blog.api";
import { PATHS } from "@/routes/paths";
import { ArrowRight } from "lucide-react";
import { Link } from "react-router";
import { QueryState } from "@/components/shared/query-state";
import { SectionContainer } from "@/components/shared/section-container";
import { SectionHeading } from "@/components/shared/section-heading";
import { BlogCard } from "@/components/shared/blog-card";

const GRID_CLASS = "grid gap-4 md:grid-cols-3";

function VisitBlogButton({ className }: { className?: string }) {
  return (
    <Button
      asChild
      variant="outline"
      className={cn(
        "h-11 shrink-0 border-primary px-5 text-base font-semibold text-primary hover:bg-primary/10 hover:text-primary dark:border-primary",
        className,
      )}
    >
      <Link to={PATHS.blog}>
        Visit our blog
        <ArrowRight data-icon="inline-end" />
      </Link>
    </Button>
  );
}

/** Latest three blog articles. */
export function BlogSection() {
  const { data, isLoading, isError, refetch } = useGetBlogsQuery({
    page: 1,
    limit: 3,
  });
  const articles = data?.data?.items ?? [];

  return (
    <SectionContainer className="bg-card" innerClassName="flex flex-col gap-10">
      <div className="flex items-end justify-between gap-4">
        <SectionHeading
          eyebrow="Our Latest Blog"
          title=""
          highlight="Tips, Stories"
          titleSuffix=" and More"
          description="Helpful guides, success stories and updates to help you get the most out of Taskora."
        />
        <VisitBlogButton className="hidden md:inline-flex" />
      </div>

      <QueryState
        isLoading={isLoading}
        isError={isError}
        isEmpty={articles.length === 0}
        onRetry={refetch}
        loading={
          <div className={GRID_CLASS} aria-busy="true">
            {Array.from({ length: 3 }, (_, index) => (
              <Skeleton key={index} className="h-110 rounded-xl" />
            ))}
          </div>
        }
        errorMessage="Failed to load articles"
        emptyMessage="No articles published yet."
      >
        <ul className={GRID_CLASS}>
          {articles.map((article) => (
            <li key={article.id}>
              <BlogCard article={article} />
            </li>
          ))}
        </ul>
      </QueryState>

      <VisitBlogButton className="w-full md:hidden" />
    </SectionContainer>
  );
}
