import { Button } from "@/components/ui/button";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import { useSearchCategoriesInfiniteQuery } from "@/redux/apis/category.api";
import type { T_ai_category } from "@/types/post-task";
import { cn } from "cn";
import { Check, LayoutGrid, Loader2, Sparkles } from "lucide-react";
import type { ReactNode } from "react";
import type { PostTaskCategory } from "./post-task-options";

type CategoryMenuListProps = {
  search: string;
  aiSuggestions: T_ai_category[];
  value: PostTaskCategory | null;
  onSelect: (category: PostTaskCategory) => void;
};

function SectionHeader({
  icon,
  title,
  className,
}: {
  icon: ReactNode;
  title: string;
  className: string;
}) {
  return (
    <li
      role="presentation"
      className={cn(
        "flex items-center gap-1.5 px-3 py-1.5 text-[10.5px] font-bold tracking-wide uppercase",
        className,
      )}
    >
      {icon}
      {title}
    </li>
  );
}

/** Body of the category dropdown: AI suggestions, then the API list. */
export function CategoryMenuList({
  search,
  aiSuggestions,
  value,
  onSelect,
}: CategoryMenuListProps) {
  const query = useDebouncedValue(search.trim(), 300);
  const {
    data,
    isLoading,
    isError,
    refetch,
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  } = useSearchCategoriesInfiniteQuery(query);
  const sentinel = useLoadMoreOnScroll({
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  });

  const needle = search.trim().toLowerCase();
  const aiItems = aiSuggestions.filter((category) =>
    category.label.toLowerCase().includes(needle),
  );
  const seen = new Set<string>();
  const categories = (data?.pages ?? [])
    .flatMap((page) => page.data ?? [])
    .filter((category) => !seen.has(category.id) && seen.add(category.id));
  const hasError = isError && categories.length === 0;

  if (
    aiItems.length === 0 &&
    categories.length === 0 &&
    !isLoading &&
    !hasError
  ) {
    return (
      <p className="px-3 py-5 text-center text-[13px] text-muted-foreground">
        No matching categories found.
      </p>
    );
  }

  return (
    <ul
      role="listbox"
      aria-label="Categories"
      className="max-h-85 overflow-y-auto py-1"
    >
      {aiItems.length > 0 && (
        <>
          <SectionHeader
            icon={<Sparkles className="size-3.5" aria-hidden />}
            title="AI Suggested"
            className="bg-ai/5 text-ai"
          />
          {aiItems.map((category) => {
            const selected = value?.fromAi && value.id === category.value;
            return (
              <li
                key={`ai-${category.value}`}
                role="option"
                aria-selected={selected}
              >
                <button
                  type="button"
                  onClick={() =>
                    onSelect({
                      id: category.value,
                      name: category.label,
                      fromAi: true,
                    })
                  }
                  className={cn(
                    "flex w-full items-center gap-2 px-3 py-2.5 text-left text-sm hover:bg-ai/5",
                    selected
                      ? "bg-ai/10 font-semibold text-ai"
                      : "font-medium text-foreground",
                  )}
                >
                  <Sparkles className="size-4 shrink-0 text-ai" aria-hidden />
                  <span className="flex-1 truncate">{category.label}</span>
                  <span className="rounded bg-ai/15 px-1.5 py-0.5 text-[10px] font-bold text-ai">
                    AI Pick
                  </span>
                  {selected && (
                    <Check className="size-4 shrink-0 text-ai" aria-hidden />
                  )}
                </button>
              </li>
            );
          })}
          <li role="presentation" className="h-px bg-border" />
        </>
      )}

      <SectionHeader
        icon={<LayoutGrid className="size-3.5" aria-hidden />}
        title={aiSuggestions.length > 0 ? "All Categories" : "Categories"}
        className="bg-background text-muted-foreground"
      />

      {isLoading ? (
        <li role="presentation" className="flex justify-center py-4">
          <Loader2
            className="size-5 animate-spin text-primary"
            aria-label="Loading categories"
          />
        </li>
      ) : hasError ? (
        <li
          role="presentation"
          className="flex items-center justify-between gap-2 px-3 py-2"
        >
          <span className="text-[12.5px] text-destructive">
            Failed to load categories
          </span>
          <Button
            type="button"
            variant="ghost"
            size="sm"
            onClick={() => void refetch()}
          >
            Retry
          </Button>
        </li>
      ) : (
        <>
          {categories.map((category) => {
            const selected = !value?.fromAi && value?.id === category.id;
            return (
              <li key={category.id} role="option" aria-selected={selected}>
                <button
                  type="button"
                  onClick={() =>
                    onSelect({
                      id: category.id,
                      name: category.name,
                      fromAi: false,
                    })
                  }
                  className={cn(
                    "flex w-full items-center gap-2 px-3 py-2.5 text-left text-sm hover:bg-accent",
                    selected
                      ? "bg-primary/10 font-semibold text-accent-foreground"
                      : "text-foreground",
                  )}
                >
                  <span className="flex-1 truncate">{category.name}</span>
                  {selected && (
                    <Check
                      className="size-4 shrink-0 text-primary"
                      aria-hidden
                    />
                  )}
                </button>
              </li>
            );
          })}
          <li role="presentation">
            <div ref={sentinel} className="flex justify-center">
              {isFetchingNextPage && (
                <Loader2
                  className="my-2.5 size-4.5 animate-spin text-primary"
                  aria-label="Loading more"
                />
              )}
            </div>
          </li>
        </>
      )}
    </ul>
  );
}
