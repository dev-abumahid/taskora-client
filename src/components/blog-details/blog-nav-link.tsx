import { cn } from "@/lib/utils";
import { PATHS } from "@/routes/paths";
import { ArrowLeft, ArrowRight } from "lucide-react";
import { Link } from "react-router";

type BlogNavLinkProps = {
  /** "back": ← Back to blogs; "all": All articles →. */
  variant: "back" | "all";
  className?: string;
};

/** Link back to the blog list. */
export function BlogNavLink({ variant, className }: BlogNavLinkProps) {
  return (
    <Link
      to={PATHS.blog}
      className={cn(
        "group inline-flex items-center gap-1.5 rounded-md text-sm font-semibold text-muted-foreground transition-colors hover:text-primary focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none",
        variant === "all" && "text-base text-primary",
        className,
      )}
    >
      {variant === "back" ? (
        <>
          <ArrowLeft
            className="size-4 transition-transform group-hover:-translate-x-0.5"
            aria-hidden
          />
          Back to blogs
        </>
      ) : (
        <>
          All articles
          <ArrowRight
            className="size-4.5 transition-transform group-hover:translate-x-0.5"
            aria-hidden
          />
        </>
      )}
    </Link>
  );
}
