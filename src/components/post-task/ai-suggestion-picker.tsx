import {
  Popover,
  PopoverAnchor,
  PopoverContent,
} from "@/components/ui/popover";
import type { T_ai_category } from "@/types/post-task";
import { cn } from "cn";
import { CheckCircle2, Circle, Loader2, Sparkles, X } from "lucide-react";
import { useState } from "react";

type AiSuggestionPickerProps = {
  isLoading: boolean;
  categories: T_ai_category[];
  selectedId: string | undefined;
  /** Runs the analysis; resolves to the suggestions. */
  onAnalyze: () => Promise<T_ai_category[]>;
  onSelect: (category: T_ai_category) => void;
};

/** "Ask Taskora AI" button; its suggestions open in a bubble above it. */
export function AiSuggestionPicker({
  isLoading,
  categories,
  selectedId,
  onAnalyze,
  onSelect,
}: AiSuggestionPickerProps) {
  const [open, setOpen] = useState(false);

  const analyze = async () => {
    setOpen(false);
    const suggestions = await onAnalyze();
    if (suggestions.length > 0) setOpen(true);
  };

  return (
    <Popover open={open} onOpenChange={setOpen}>
      <PopoverAnchor asChild>
        <button
          type="button"
          onClick={() => void analyze()}
          disabled={isLoading}
          title={
            categories.length > 0
              ? "Re-analyze description with AI"
              : "Get AI category suggestions from your description"
          }
          className="flex h-12 shrink-0 items-center justify-center gap-1.5 rounded-lg bg-linear-to-br from-ai to-primary px-3.5 text-[13px] font-semibold tracking-wide text-ai-foreground shadow-md shadow-ai/30 transition-opacity hover:opacity-90 focus-visible:ring-3 focus-visible:ring-ring/50 focus-visible:outline-none disabled:cursor-wait"
        >
          {isLoading ? (
            <>
              <Loader2 className="size-4 animate-spin" aria-hidden />
              AI...
            </>
          ) : (
            <>
              <Sparkles className="size-4" aria-hidden />
              <span className="hidden sm:inline">Ask Taskora AI</span>
              <span className="sm:hidden">Ask AI</span>
            </>
          )}
        </button>
      </PopoverAnchor>

      <PopoverContent
        side="top"
        align="start"
        sideOffset={8}
        className="w-auto max-w-62.5 border-ai/30 px-4 py-3 shadow-lg shadow-ai/15"
      >
        <div className="mb-1.5 flex items-center gap-1.5 text-xs font-bold text-ai">
          <Sparkles className="size-3.5" aria-hidden />
          <span className="flex-1">AI Suggestions</span>
          <button
            type="button"
            onClick={() => setOpen(false)}
            aria-label="Close AI suggestions"
            className="rounded-full p-0.5 text-muted-foreground hover:text-foreground"
          >
            <X className="size-3.5" aria-hidden />
          </button>
        </div>
        <ul className="flex flex-col">
          {categories.map((category) => {
            const selected = category.value === selectedId;
            const Icon = selected ? CheckCircle2 : Circle;
            return (
              <li key={category.value}>
                <button
                  type="button"
                  onClick={() => {
                    onSelect(category);
                    setOpen(false);
                  }}
                  className={cn(
                    "flex w-full items-center gap-2 rounded-md px-1.5 py-1.5 text-left text-sm hover:bg-ai/5",
                    selected
                      ? "bg-ai/10 font-semibold text-ai"
                      : "text-foreground",
                  )}
                >
                  <Icon
                    className={cn(
                      "size-4 shrink-0",
                      selected ? "text-ai" : "text-muted-foreground/60",
                    )}
                    aria-hidden
                  />
                  <span className="truncate">{category.label}</span>
                </button>
              </li>
            );
          })}
        </ul>
      </PopoverContent>
    </Popover>
  );
}
