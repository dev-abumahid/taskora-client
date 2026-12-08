import { BlogArticlesSection } from "@/components/blog/blog-articles-section";
import { useBlogFilters } from "@/components/blog/blog-filters";
import { BlogHero } from "@/components/blog/blog-hero";
import { BlogNewsletter } from "@/components/blog/blog-newsletter";

export default function BlogPage() {
  const { filters, setFilters } = useBlogFilters();

  return (
    <>
      <BlogHero
        search={filters.search}
        onSearch={(search) => setFilters({ search })}
      />
      <BlogArticlesSection filters={filters} onChange={setFilters} />
      <BlogNewsletter />
    </>
  );
}
