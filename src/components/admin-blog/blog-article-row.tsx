import { BlobImage } from "@/components/shared/blob-image";
import { Badge } from "@/components/ui/badge";
import { formatDate } from "@/lib/format";
import type { T_blog_article } from "@/types/blog";
import { FileText } from "lucide-react";
import { BlogRowMenu } from "./blog-row-menu";

type BlogArticleRowProps = {
  article: T_blog_article;
  onEdit: () => void;
  onDelete: () => void;
};

/** Columns shared by the header row and article rows (from md up). */
export const BLOG_ROW_GRID =
  "md:grid md:grid-cols-[minmax(0,6fr)_minmax(0,2fr)_minmax(0,2fr)_2.5rem] md:items-center md:gap-4";

/** One article: cover, title and summary, category, date and actions. */
export function BlogArticleRow({
  article,
  onEdit,
  onDelete,
}: BlogArticleRowProps) {
  return (
    <li
      className={`relative flex flex-col gap-3 px-4 py-4 transition-colors hover:bg-muted/40 sm:px-6 ${BLOG_ROW_GRID}`}
    >
      <div className="flex min-w-0 items-center gap-3 pr-10 md:pr-0">
        <BlobImage
          url={article.coverImage}
          className="aspect-[1.6] w-20 shrink-0 rounded-md border object-cover"
          fallback={<FileText className="size-5" aria-hidden />}
        />
        <div className="min-w-0">
          {/* The whole row opens the editor, like the Flutter list. */}
          <button
            type="button"
            onClick={onEdit}
            className="line-clamp-2 text-left font-semibold text-foreground after:absolute after:inset-0 hover:underline focus-visible:outline-none focus-visible:after:ring-3 focus-visible:after:ring-ring/50 focus-visible:after:ring-inset"
          >
            {article.title}
          </button>
          <p className="truncate text-xs text-muted-foreground">
            {article.shortDesc}
          </p>
        </div>
      </div>

      <div className="flex flex-wrap items-center gap-x-3 gap-y-1 md:contents">
        <div>
          <Badge variant="secondary" className="max-w-full truncate">
            {article.category}
          </Badge>
        </div>
        <p className="text-xs text-muted-foreground md:text-sm">
          <span className="md:block md:text-foreground">
            {formatDate(article.createdAt)}
          </span>
          <span className="md:hidden"> · </span>
          <span className="md:block md:text-xs">
            {article.readingTime} min read
          </span>
        </p>
      </div>

      <div className="absolute top-3 right-3 z-10 md:static md:justify-self-end">
        <BlogRowMenu
          id={article.id}
          title={article.title}
          onEdit={onEdit}
          onDelete={onDelete}
        />
      </div>
    </li>
  );
}
