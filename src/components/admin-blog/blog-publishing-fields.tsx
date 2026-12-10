import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Controller, useFormContext } from "react-hook-form";
import {
  BLOG_CATEGORY_OPTIONS,
  type BlogFormValues,
} from "./blog-editor-values";
import { BlogPanel } from "./blog-panel";
import { BlogTextField } from "./blog-text-field";

/** Category and reading time. */
export function BlogPublishingFields({
  originalCategory,
}: {
  originalCategory?: string;
}) {
  const { control } = useFormContext<BlogFormValues>();
  // Keep an older category the fixed list no longer has.
  const options = [
    ...new Set([...BLOG_CATEGORY_OPTIONS, originalCategory ?? ""]),
  ].filter(Boolean);

  return (
    <BlogPanel title="Publishing details">
      <Controller
        control={control}
        name="category"
        rules={{ validate: (value) => Boolean(value) || "Select a category" }}
        render={({ field, fieldState }) => (
          <div className="space-y-2">
            <label
              id="blog-category-label"
              className="text-sm font-medium text-foreground"
            >
              Category
            </label>
            <Select value={field.value} onValueChange={field.onChange}>
              <SelectTrigger
                ref={field.ref}
                aria-labelledby="blog-category-label"
                aria-invalid={Boolean(fieldState.error)}
                className="w-full"
                onBlur={field.onBlur}
              >
                <SelectValue placeholder="Select a category" />
              </SelectTrigger>
              <SelectContent position="popper">
                {options.map((option) => (
                  <SelectItem key={option} value={option}>
                    {option}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
            {fieldState.error && (
              <p className="text-xs text-destructive">
                {fieldState.error.message}
              </p>
            )}
          </div>
        )}
      />
      <BlogTextField
        name="readingTime"
        label="Minutes to read"
        placeholder="5"
        inputMode="numeric"
        rules={{
          validate: (value) =>
            /^\s*\d+\s*$/.test(String(value)) && Number(value) > 0
              ? true
              : "Enter a positive integer",
        }}
      />
    </BlogPanel>
  );
}
