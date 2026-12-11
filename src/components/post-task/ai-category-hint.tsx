import type { AiSuggestionStatus } from "@/hooks/use-ai-category-suggestions";
import { cn } from "cn";
import { Info, Sparkles } from "lucide-react";

type AiCategoryHintProps = {
  status: AiSuggestionStatus;
  count: number;
};

/** One-line help under the Category row explaining the AI suggestions. */
export function AiCategoryHint({ status, count }: AiCategoryHintProps) {
  const message =
    status === "loading"
      ? "AI is analyzing your description to match the best category..."
      : status === "success"
        ? `AI suggested ${count} categor${count === 1 ? "y" : "ies"} — pick one or choose any category from the dropdown.`
        : status === "failure"
          ? "AI suggestions unavailable right now. Please select a category from the dropdown."
          : 'Write your description above and tap "Ask AI" for instant category suggestions.';
  const Icon = status === "failure" ? Info : Sparkles;

  return (
    <p
      aria-live="polite"
      className={cn(
        "flex items-start gap-1.5 text-xs leading-snug",
        status === "loading" ? "text-ai" : "text-muted-foreground",
      )}
    >
      <Icon
        className={cn(
          "mt-px size-3.5 shrink-0",
          status === "failure" ? "text-warning" : "text-ai",
        )}
        aria-hidden
      />
      {message}
    </p>
  );
}
