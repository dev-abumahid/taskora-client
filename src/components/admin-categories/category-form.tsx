import { Button } from "@/components/ui/button";
import { DialogClose, DialogFooter } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { getApiErrorMessage } from "@/lib/api-error";
import { LoaderCircle } from "lucide-react";
import { Controller, FormProvider, useForm } from "react-hook-form";
import {
  CATEGORY_MEDIA,
  type CategoryFormValues,
} from "./category-form-values";
import { CategoryMediaField } from "./category-media-field";
import { CategorySkillsEditor } from "./category-skills-editor";
import { CategoryTextListField } from "./category-text-list-field";
import { useSaveCategory } from "./use-save-category";

type CategoryFormProps = {
  /** Set when editing. */
  categoryId?: string;
  defaultValues: CategoryFormValues;
  onSaved: () => void;
};

/** Name, MCC, services, skills and media of a category. */
export function CategoryForm({
  categoryId,
  defaultValues,
  onSaved,
}: CategoryFormProps) {
  const form = useForm<CategoryFormValues>({ defaultValues });
  const {
    control,
    register,
    handleSubmit,
    setError,
    clearErrors,
    formState: { errors, isSubmitting },
  } = form;
  const save = useSaveCategory(categoryId);
  const showError = (message: string) => setError("root", { message });

  const submit = handleSubmit(async (values) => {
    clearErrors("root");
    try {
      await save(values);
      onSaved();
    } catch (error) {
      showError(
        getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Could not save this category.",
        ),
      );
    }
  });

  return (
    <FormProvider {...form}>
      <form onSubmit={submit} noValidate className="space-y-5">
        <div className="grid gap-4 sm:grid-cols-[1fr_10rem]">
          <div className="space-y-2">
            <label
              htmlFor="category-name"
              className="text-sm font-medium text-foreground"
            >
              Name *
            </label>
            <Input
              id="category-name"
              placeholder="e.g. Home Cleaning, Plumbing, IT Consulting"
              autoComplete="off"
              aria-invalid={Boolean(errors.name)}
              aria-describedby={errors.name ? "category-name-error" : undefined}
              {...register("name", {
                validate: (value) =>
                  Boolean(value.trim()) || "Category name is required",
              })}
            />
            {errors.name && (
              <p id="category-name-error" className="text-xs text-destructive">
                {errors.name.message}
              </p>
            )}
          </div>
          <div className="space-y-2">
            <label
              htmlFor="category-mcc"
              className="text-sm font-medium text-foreground"
            >
              MCC Code
            </label>
            <Input
              id="category-mcc"
              placeholder="e.g. 1711"
              inputMode="numeric"
              autoComplete="off"
              {...register("mcc")}
            />
          </div>
        </div>

        <CategoryTextListField
          name="services"
          title="Services"
          noun="service"
          addLabel="Add Item"
          emptyMessage='No services added. Click "Add Item" to add one.'
        />

        {categoryId ? (
          <CategorySkillsEditor categoryId={categoryId} onError={showError} />
        ) : (
          <CategoryTextListField
            name="newSkills"
            title="Skills"
            noun="skill"
            addLabel="Add Skill"
            emptyMessage='No skills added. Click "Add Skill" to add one.'
          />
        )}

        <section className="space-y-3" aria-labelledby="category-media">
          <div>
            <h3
              id="category-media"
              className="text-sm font-medium text-foreground"
            >
              Category Media
            </h3>
            <p className="text-xs text-muted-foreground">
              Pick image files from your computer. They are uploaded securely.
            </p>
          </div>
          <div className="grid gap-3 sm:grid-cols-2">
            {CATEGORY_MEDIA.map(({ key, label }) => (
              <Controller
                key={key}
                control={control}
                name={key}
                render={({ field }) => (
                  <CategoryMediaField
                    label={label}
                    value={field.value}
                    onChange={field.onChange}
                    onError={showError}
                  />
                )}
              />
            ))}
          </div>
        </section>

        {errors.root?.message && (
          <p
            role="alert"
            className="rounded-lg border border-destructive/30 bg-destructive/10 px-3 py-2 text-sm whitespace-pre-line text-destructive"
          >
            {errors.root.message}
          </p>
        )}

        <DialogFooter>
          <DialogClose asChild>
            <Button type="button" variant="outline">
              Cancel
            </Button>
          </DialogClose>
          <Button type="submit" disabled={isSubmitting}>
            {isSubmitting && (
              <LoaderCircle className="animate-spin" aria-hidden />
            )}
            {categoryId ? "Save Changes" : "Create Category"}
          </Button>
        </DialogFooter>
      </form>
    </FormProvider>
  );
}
