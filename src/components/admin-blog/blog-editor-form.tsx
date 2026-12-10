import { Button } from "@/components/ui/button";
import { DialogClose, DialogFooter } from "@/components/ui/dialog";
import { getApiErrorMessage } from "@/lib/api-error";
import type { T_blog_detail } from "@/types/blog";
import { Check, LoaderCircle } from "lucide-react";
import { FormProvider, useForm } from "react-hook-form";
import { BlogCoverField } from "./blog-cover-field";
import { toBlogFormValues, type BlogFormValues } from "./blog-editor-values";
import { BlogPanel } from "./blog-panel";
import { BlogPublishingFields } from "./blog-publishing-fields";
import { BlogTextField } from "./blog-text-field";
import { MarkdownBodyField } from "./markdown-body-field";
import { useSaveBlog } from "./use-save-blog";

type BlogEditorFormProps = {
  /** The article being edited; omitted for a new one. */
  original?: T_blog_detail;
  onSavingChange: (saving: boolean) => void;
  onSaved: () => void;
};

/** Writing, cover and publishing panels plus Publish / Save. */
export function BlogEditorForm({
  original,
  onSavingChange,
  onSaved,
}: BlogEditorFormProps) {
  const form = useForm<BlogFormValues>({
    defaultValues: toBlogFormValues(original),
    shouldFocusError: true,
  });
  const {
    handleSubmit,
    setError,
    formState: { errors, isSubmitting },
  } = form;
  const save = useSaveBlog(original);

  const submit = handleSubmit(async (values) => {
    onSavingChange(true);
    try {
      await save(values);
      onSaved();
    } catch (error) {
      setError("root", {
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Could not save this article. Please try again.",
        ),
      });
    } finally {
      onSavingChange(false);
    }
  });

  return (
    <FormProvider {...form}>
      <form onSubmit={submit} noValidate className="space-y-4">
        <fieldset
          disabled={isSubmitting}
          className="grid gap-4 lg:grid-cols-[minmax(0,1fr)_18rem] xl:grid-cols-[minmax(0,1fr)_20rem]"
        >
          <BlogPanel className="min-w-0">
            <BlogTextField
              name="title"
              label="Title"
              placeholder="Article title"
              maxLength={255}
            />
            <BlogTextField
              name="shortDesc"
              label="Short description"
              placeholder="Summary shown on article cards"
              multiline
            />
            <MarkdownBodyField />
          </BlogPanel>

          <div className="grid content-start gap-4 sm:grid-cols-2 lg:grid-cols-1">
            <BlogCoverField originalUrl={original?.coverImage} />
            <BlogPublishingFields originalCategory={original?.category} />
          </div>
        </fieldset>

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
            <Button type="button" variant="outline" disabled={isSubmitting}>
              Cancel
            </Button>
          </DialogClose>
          <Button type="submit" disabled={isSubmitting}>
            {isSubmitting ? (
              <LoaderCircle className="animate-spin" aria-hidden />
            ) : (
              <Check aria-hidden />
            )}
            {isSubmitting
              ? "Saving…"
              : original
                ? "Save changes"
                : "Publish article"}
          </Button>
        </DialogFooter>
      </form>
    </FormProvider>
  );
}
