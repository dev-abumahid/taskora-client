import { BlobImage } from "@/components/shared/blob-image";
import { formatDate } from "@/lib/format";
import type { T_blog_article } from "@/types/blog";
import { CalendarDays, Clock, FileText } from "lucide-react";

/** Category, title, summary, date and reading time beside the cover. */
export function ArticleHeader({ article }: { article: T_blog_article }) {
  return (
    <header className="bg-linear-to-br from-accent via-accent/40 to-background px-5 py-7 sm:px-10 sm:py-11">
      <div className="mx-auto grid max-w-176 gap-7 lg:max-w-280 lg:grid-cols-[11fr_10fr] lg:items-center lg:gap-12">
        <div className="flex flex-col gap-4">
          <p className="text-sm font-bold tracking-[0.15em] text-primary uppercase">
            {article.category}
          </p>
          <h1 className="text-[2rem] leading-[1.1] font-bold tracking-tight text-foreground sm:text-[2.625rem] xl:text-5xl">
            {article.title}
          </h1>
          <p className="text-base leading-relaxed text-muted-foreground sm:text-lg">
            {article.shortDesc}
          </p>
          <p className="flex flex-wrap items-center gap-x-4 gap-y-1 text-sm text-muted-foreground">
            <span className="flex items-center gap-1.5">
              <CalendarDays className="size-4 text-primary" aria-hidden />
              <time dateTime={article.createdAt}>
                {formatDate(article.createdAt)}
              </time>
            </span>
            <span className="flex items-center gap-1.5">
              <Clock className="size-4 text-primary" aria-hidden />
              {article.readingTime} min read
            </span>
          </p>
        </div>
        <BlobImage
          url={article.coverImage}
          alt=""
          className="aspect-[1.95] w-full rounded-[1.25rem] object-cover shadow-lg shadow-primary/5 lg:aspect-[1.55]"
          fallback={<FileText className="size-10" aria-hidden />}
        />
      </div>
    </header>
  );
}
