import { Button } from "@/components/ui/button";
import { ChevronLeft, ChevronRight } from "lucide-react";

type BlogPaginationProps = {
  page: number;
  totalPages: number;
  onPage: (page: number) => void;
};

export function BlogPagination({
  page,
  totalPages,
  onPage,
}: BlogPaginationProps) {
  if (totalPages <= 1 && page === 1) return null;

  return (
    <nav
      aria-label="Article pages"
      className="flex items-center justify-center gap-3"
    >
      <Button
        variant="ghost"
        size="icon"
        aria-label="Previous page"
        disabled={page <= 1}
        onClick={() => onPage(page - 1)}
      >
        <ChevronLeft />
      </Button>
      <span className="text-sm text-muted-foreground" aria-live="polite">
        Page {page} of {Math.max(totalPages, 1)}
      </span>
      <Button
        variant="ghost"
        size="icon"
        aria-label="Next page"
        disabled={page >= totalPages}
        onClick={() => onPage(page + 1)}
      >
        <ChevronRight />
      </Button>
    </nav>
  );
}
