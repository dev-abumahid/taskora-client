import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Plus, X } from "lucide-react";
import type { ReactNode } from "react";
import { useFieldArray, useFormContext } from "react-hook-form";
import type { CategoryFormValues } from "./category-form-values";

type CategoryTextListFieldProps = {
  name: "services" | "newSkills";
  title: string;
  /** Singular noun used in placeholders and labels, e.g. "service". */
  noun: string;
  addLabel: string;
  emptyMessage: string;
  /** Extra controls shown under the list (e.g. "Save New Skills"). */
  footer?: ReactNode;
};

/**
 * A growable list of text inputs. Enter in a row adds a new row below it
 * instead of submitting the form.
 */
export function CategoryTextListField({
  name,
  title,
  noun,
  addLabel,
  emptyMessage,
  footer,
}: CategoryTextListFieldProps) {
  const { control, register } = useFormContext<CategoryFormValues>();
  const { fields, append, insert, remove } = useFieldArray({ control, name });

  return (
    <fieldset className="space-y-2">
      <div className="flex items-center justify-between gap-2">
        <legend className="text-sm font-medium text-foreground">{title}</legend>
        <Button
          type="button"
          variant="ghost"
          size="sm"
          className="text-primary"
          onClick={() => append({ value: "" })}
        >
          <Plus aria-hidden />
          {addLabel}
        </Button>
      </div>

      {fields.length === 0 ? (
        <p className="rounded-lg border border-dashed px-3 py-4 text-center text-xs text-muted-foreground">
          {emptyMessage}
        </p>
      ) : (
        <ul className="space-y-2">
          {fields.map((field, index) => (
            <li key={field.id} className="flex items-center gap-2">
              <Input
                placeholder={`${noun} ${index + 1}`}
                aria-label={`${noun} ${index + 1}`}
                autoComplete="off"
                className="h-9"
                {...register(`${name}.${index}.value`)}
                onKeyDown={(event) => {
                  if (event.key !== "Enter") return;
                  event.preventDefault();
                  insert(index + 1, { value: "" });
                }}
              />
              <Button
                type="button"
                variant="ghost"
                size="icon-sm"
                aria-label={`Remove ${noun} ${index + 1}`}
                className="text-muted-foreground hover:text-destructive"
                onClick={() => remove(index)}
              >
                <X />
              </Button>
            </li>
          ))}
        </ul>
      )}
      {footer}
    </fieldset>
  );
}
