import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { useAiCategorySuggestions } from "@/hooks/use-ai-category-suggestions";
import { Controller, useFormContext, useWatch } from "react-hook-form";
import { AiCategoryHint } from "./ai-category-hint";
import { AiSuggestionPicker } from "./ai-suggestion-picker";
import { CategorySelectorField } from "./category-selector-field";
import { PostTaskField } from "./post-task-field";
import type { PostTaskFormValues } from "./post-task-options";

const TITLE_MAX = 160;
const DESCRIPTION_MAX = 2000;

function CharCount({ value, max }: { value: string; max: number }) {
  return (
    <span className="-mt-1 self-end text-xs text-muted-foreground">
      {value.length}/{max}
    </span>
  );
}

/** Service title, description and category (with AI suggestions). */
export function TaskDetailsFields() {
  const {
    register,
    control,
    getValues,
    setValue,
    setError,
    clearErrors,
    formState: { errors },
  } = useFormContext<PostTaskFormValues>();
  const [title, description, category] = useWatch({
    control,
    name: ["title", "description", "category"],
  });
  const ai = useAiCategorySuggestions();

  const askAi = async () => {
    if (!getValues("description").trim()) {
      setError("description", {
        message: "Enter a description first to get AI category suggestions.",
      });
      return [];
    }
    clearErrors("description");
    const suggestions = await ai.analyze(getValues("description"));
    // Like Flutter, the first suggestion is picked for the user.
    const [first] = suggestions;
    if (first) {
      setValue(
        "category",
        { id: first.value, name: first.label, fromAi: true },
        { shouldValidate: true },
      );
    }
    return suggestions;
  };

  return (
    <>
      <PostTaskField
        label="Service Title"
        required
        htmlFor="post-task-title"
        error={errors.title?.message}
      >
        <Input
          id="post-task-title"
          placeholder="e.g. Deep Clean 3 bedroom"
          maxLength={TITLE_MAX}
          aria-invalid={Boolean(errors.title)}
          className="h-12 bg-card px-3 dark:bg-card"
          {...register("title", {
            validate: (value) => !!value.trim() || "Please write the title.",
          })}
        />
        <CharCount value={title} max={TITLE_MAX} />
      </PostTaskField>

      <PostTaskField
        label="Description"
        required
        htmlFor="post-task-description"
        error={errors.description?.message}
      >
        <Textarea
          id="post-task-description"
          rows={4}
          placeholder="My house is very dirty and I want to get it dirt free."
          maxLength={DESCRIPTION_MAX}
          aria-invalid={Boolean(errors.description)}
          className="min-h-28 bg-card px-3 py-3 dark:bg-card"
          {...register("description", {
            validate: (value) =>
              !!value.trim() || "Please write the description.",
          })}
        />
        <CharCount value={description} max={DESCRIPTION_MAX} />
      </PostTaskField>

      <PostTaskField
        label="Category"
        required
        htmlFor="post-task-category"
        error={errors.category?.message}
      >
        <div className="flex items-center gap-3 sm:gap-4">
          <AiSuggestionPicker
            isLoading={ai.status === "loading"}
            categories={ai.categories}
            selectedId={category?.fromAi ? category.id : undefined}
            onAnalyze={askAi}
            onSelect={(picked) =>
              setValue(
                "category",
                { id: picked.value, name: picked.label, fromAi: true },
                { shouldValidate: true },
              )
            }
          />
          <Controller
            control={control}
            name="category"
            rules={{
              validate: (value) =>
                value !== null || "Please select a category.",
            }}
            render={({ field, fieldState }) => (
              <CategorySelectorField
                id="post-task-category"
                value={field.value}
                onChange={field.onChange}
                aiSuggestions={ai.categories}
                invalid={fieldState.invalid}
              />
            )}
          />
        </div>
        <AiCategoryHint status={ai.status} count={ai.categories.length} />
      </PostTaskField>
    </>
  );
}
