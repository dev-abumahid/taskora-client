import { ImageWithFallback } from "@/components/shared/image-with-fallback";
import { formatDate } from "@/lib/format";
import { PATHS } from "@/routes/paths";
import type { T_blog_article } from "@/types/blog";
import { ArrowRight, CalendarDays } from "lucide-react";
import { Link } from "react-router";

/** First article of the page, shown large with its image beside the text. */
export function FeaturedArticleCard({ article }: { article: T_blog_article }) {
  return (
    <Link
      to={PATHS.blogArticle(article.id)}
      className="group grid gap-5 rounded-[1.25rem] focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none sm:grid-cols-[48fr_52fr] sm:items-center sm:gap-7"
    >
      <span className="relative block h-55 overflow-hidden rounded-[1.25rem] bg-accent shadow-lg shadow-primary/5 sm:h-85">
        <ImageWithFallback
          src={article.coverImage}
          alt=""
          className="size-full object-cover transition-transform duration-300 group-hover:scale-105"
        />
        <span className="absolute top-4 left-4 rounded-full bg-card px-3.5 py-1.75 text-[0.8rem] font-bold text-primary shadow-md">
          {article.category}
        </span>
      </span>

      <span className="flex flex-col gap-3">
        <span className="flex items-center gap-2 text-sm text-muted-foreground">
          <CalendarDays className="size-4.5 text-primary" aria-hidden />
          {formatDate(article.createdAt)} · {article.readingTime} min read
        </span>
        <span className="line-clamp-3 text-2xl leading-snug font-bold text-foreground group-hover:text-primary lg:text-[1.75rem]">
          {article.title}
        </span>
        <span className="line-clamp-4 text-[0.95rem] leading-relaxed text-muted-foreground lg:text-base">
          {article.shortDesc}
        </span>
        <span className="mt-1 flex items-center gap-1.5 font-bold text-primary">
          Read More
          <ArrowRight
            className="size-4.5 transition-transform group-hover:translate-x-1"
            aria-hidden
          />
        </span>
      </span>
    </Link>
  );
}
