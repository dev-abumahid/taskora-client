import { useAnalyzeTaskDescriptionMutation } from "@/redux/apis/post-task.api";
import type { T_ai_category } from "@/types/post-task";
import { useState } from "react";

export type AiSuggestionStatus = "idle" | "loading" | "success" | "failure";

/**
 * Category suggestions from Taskora AI for a task description
 * (ai_analysis_provider.dart). `analyze` resolves to the suggestions.
 */
export function useAiCategorySuggestions() {
  const [analyzeDescription, { isLoading }] =
    useAnalyzeTaskDescriptionMutation();
  const [categories, setCategories] = useState<T_ai_category[]>([]);
  const [failed, setFailed] = useState(false);

  const analyze = async (description: string) => {
    const text = description.trim();
    if (!text) {
      setCategories([]);
      setFailed(false);
      return [];
    }
    const result = await analyzeDescription(text);
    if (result.error) {
      setFailed(true);
      return [];
    }
    setFailed(false);
    setCategories(result.data);
    return result.data;
  };

  const status: AiSuggestionStatus = isLoading
    ? "loading"
    : failed
      ? "failure"
      : categories.length > 0
        ? "success"
        : "idle";

  return { categories, status, analyze };
}
