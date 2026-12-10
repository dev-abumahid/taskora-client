import type { T_blog_article } from "@/types/blog";
import { BLOG_ROW_GRID, BlogArticleRow } from "./blog-article-row";

type BlogArticleListProps = {
  articles: T_blog_article[];
  onEdit: (article: T_blog_article) => void;
  onDelete: (article: T_blog_article) => void;
};

/** Column headings (from md up) and the article rows. */
export function BlogArticleList({
  articles,
  onEdit,
  onDelete,
}: BlogArticleListProps) {
  return (
    <div>
      <div
        aria-hidden
        className={`hidden border-y bg-muted/50 px-6 py-3 text-xs font-semibold text-muted-foreground sm:text-sm ${BLOG_ROW_GRID}`}
      >
        <span>Article</span>
        <span>Category</span>
        <span>Published</span>
        <span className="sr-only">Actions</span>
      </div>
      <ul className="divide-y">
        {articles.map((article) => (
          <BlogArticleRow
            key={article.id}
            article={article}
            onEdit={() => onEdit(article)}
            onDelete={() => onDelete(article)}
          />
        ))}
      </ul>
    </div>
  );
}
