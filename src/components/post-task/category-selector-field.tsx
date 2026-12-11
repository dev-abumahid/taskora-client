import { Input } from "@/components/ui/input";
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@/components/ui/popover";
import type { T_ai_category } from "@/types/post-task";
import { cn } from "cn";
import { ChevronDown, Search, Sparkles, X } from "lucide-react";
import { useState } from "react";
import { CategoryMenuList } from "./category-menu-list";
import type { PostTaskCategory } from "./post-task-options";

type CategorySelectorFieldProps = {
  id: string;
  value: PostTaskCategory | null;
  onChange: (category: PostTaskCategory) => void;
  aiSuggestions: T_ai_category[];
  invalid?: boolean;
};

/**
 * Searchable category dropdown: AI suggestions on top, then every category
 * from the API, loaded page by page (AiCategorySelectorField in Flutter).
 */
export function CategorySelectorField({
  id,
  value,
  onChange,
  aiSuggestions,
  invalid = false,
}: CategorySelectorFieldProps) {
  const [open, setOpen] = useState(false);
  const [search, setSearch] = useState("");

  const select = (category: PostTaskCategory) => {
    onChange(category);
    setOpen(false);
  };

  return (
    <Popover
      open={open}
      onOpenChange={(next) => {
        setOpen(next);
        if (next) setSearch("");
      }}
    >
      <PopoverTrigger asChild>
        <button
          id={id}
          type="button"
          aria-invalid={invalid}
          className={cn(
            "flex h-12 w-full min-w-0 items-center gap-2 rounded-lg border bg-card px-3 text-left text-sm transition-colors outline-none focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50 aria-invalid:border-destructive",
            value?.fromAi ? "border-ai/50" : "border-input",
          )}
        >
          {value?.fromAi && (
            <Sparkles className="size-4 shrink-0 text-ai" aria-hidden />
          )}
          <span
            className={cn(
              "flex-1 truncate",
              value ? "text-foreground" : "text-muted-foreground",
              value?.fromAi && "font-medium text-ai",
            )}
          >
            {value?.name ?? "Select category"}
          </span>
          <ChevronDown
            className={cn(
              "size-4 shrink-0 text-muted-foreground transition-transform",
              open && "rotate-180",
            )}
            aria-hidden
          />
        </button>
      </PopoverTrigger>

      <PopoverContent
        align="start"
        sideOffset={6}
        className="flex max-h-(--radix-popover-content-available-height) w-(--radix-popover-trigger-width) min-w-64 flex-col p-0"
      >
        <div className="relative p-2.5">
          <Search
            className="pointer-events-none absolute top-1/2 left-5 size-4 -translate-y-1/2 text-muted-foreground"
            aria-hidden
          />
          <Input
            value={search}
            onChange={(event) => setSearch(event.target.value)}
            placeholder="Search categories..."
            aria-label="Search categories"
            className="h-9 bg-background pr-8 pl-8 text-[13px]"
            autoFocus
          />
          {search && (
            <button
              type="button"
              onClick={() => setSearch("")}
              aria-label="Clear search"
              className="absolute top-1/2 right-5 -translate-y-1/2 text-muted-foreground hover:text-foreground"
            >
              <X className="size-4" aria-hidden />
            </button>
          )}
        </div>
        <div className="h-px bg-border" />
        <CategoryMenuList
          search={search}
          aiSuggestions={aiSuggestions}
          value={value}
          onSelect={select}
        />
      </PopoverContent>
    </Popover>
  );
}
