import { ImageWithFallback } from "@/components/shared/image-with-fallback";
import { cn } from "@/lib/utils";
import { PATHS } from "@/routes/paths";
import { Link } from "react-router";
import type { PostTaskService } from "./post-task-data";

type PostTaskServiceCardProps = {
  service: PostTaskService;
};

const cardClass =
  "flex h-full min-h-28 gap-4 rounded-xl border bg-card p-3 shadow-sm transition-all";

export function PostTaskServiceCard({ service }: PostTaskServiceCardProps) {
  const content = (
    <>
      <ImageWithFallback
        src={service.imageUrl}
        alt=""
        className="w-28 shrink-0 self-stretch rounded-md object-cover sm:w-32"
      />
      <span className="flex min-w-0 flex-col justify-center gap-1">
        <span className="truncate text-base font-bold text-foreground">
          {service.title}
        </span>
        <span className="line-clamp-2 text-sm leading-snug text-muted-foreground">
          {service.description}
        </span>
      </span>
    </>
  );

  if (!service.id) return <div className={cardClass}>{content}</div>;

  return (
    <Link
      to={PATHS.categoryDetails(service.id)}
      className={cn(
        cardClass,
        "hover:-translate-y-0.5 hover:border-primary hover:shadow-md focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none",
      )}
    >
      {content}
    </Link>
  );
}
