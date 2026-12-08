import { ImageWithFallback } from "@/components/shared/image-with-fallback";
import { formatDate } from "@/lib/format";
import { PATHS } from "@/routes/paths";
import type { T_blog_article } from "@/types/blog";
import { ArrowRight } from "lucide-react";
import { Link } from "react-router";

type BlogCardProps = {
  article: T_blog_article;
};

export function BlogCard({ article }: BlogCardProps) {
  return (
    <Link
      to={PATHS.blogArticle(article.id)}
      className="group flex h-full flex-col overflow-hidden rounded-xl border bg-card shadow-sm transition-all duration-200 hover:-translate-y-1 hover:border-primary/40 hover:shadow-lg hover:shadow-primary/10 focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none"
    >
      <ImageWithFallback
        src={article.coverImage}
        alt=""
        className="h-50 w-full object-cover"
      />
      <span className="flex flex-1 flex-col p-5">
        <span className="self-start rounded-md bg-accent px-2.5 py-1 text-[0.7rem] font-bold text-primary">
          {article.category}
        </span>
        <span className="mt-4 text-sm text-muted-foreground">
          {formatDate(article.createdAt)} · {article.readingTime} min read
        </span>
        <span className="mt-2 line-clamp-2 text-xl leading-snug font-semibold text-foreground">
          {article.title}
        </span>
        <span className="mt-3 line-clamp-3 text-[0.95rem] leading-relaxed text-muted-foreground">
          {article.shortDesc}
        </span>
        <span className="mt-auto flex items-center gap-1.5 pt-5 text-[0.95rem] font-semibold text-primary">
          Read more
          <ArrowRight
            className="size-4 transition-transform group-hover:translate-x-1"
            aria-hidden
          />
        </span>
      </span>
    </Link>
  );
}
