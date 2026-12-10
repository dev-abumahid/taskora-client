import { QueryState } from "@/components/shared/query-state";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetBlogQuery } from "@/redux/apis/blog.api";
import { useState } from "react";
import { BlogEditorForm } from "./blog-editor-form";

/** `null` is closed, `"new"` writes an article, an id edits that article. */
export type BlogEditorTarget = "new" | { id: string } | null;

type BlogEditorDialogProps = {
  target: BlogEditorTarget;
  onClose: () => void;
  onSaved: (created: boolean) => void;
};

type EditorBodyProps = {
  onSavingChange: (saving: boolean) => void;
  onSaved: () => void;
};

/** Loads the full article (with its body) before showing the form. */
function EditArticleBody({ id, ...props }: EditorBodyProps & { id: string }) {
  const { data, isFetching, isError, refetch } = useGetBlogQuery(id, {
    refetchOnMountOrArgChange: true,
  });
  const ready = Boolean(data && data.id === id && !isFetching);

  return (
    <QueryState
      isLoading={!ready && !isError}
      isError={isError}
      isEmpty={false}
      onRetry={refetch}
      loading={
        <div className="grid gap-4 lg:grid-cols-[1fr_18rem]" aria-busy="true">
          <Skeleton className="h-96 rounded-xl" />
          <Skeleton className="h-96 rounded-xl" />
        </div>
      }
      errorMessage="We couldn't load this article."
      emptyMessage=""
    >
      {ready && data && <BlogEditorForm original={data} {...props} />}
    </QueryState>
  );
}

/** Write a new article or edit one. Can't be dismissed while saving. */
export function BlogEditorDialog({
  target,
  onClose,
  onSaved,
}: BlogEditorDialogProps) {
  const [saving, setSaving] = useState(false);
  const isNew = target === "new";

  return (
    <Dialog
      open={target !== null}
      onOpenChange={(open) => !open && !saving && onClose()}
    >
      <DialogContent
        showCloseButton={!saving}
        onInteractOutside={(event) => event.preventDefault()}
        className="max-h-[92dvh] overflow-y-auto sm:max-w-[min(72rem,calc(100%-2rem))]"
      >
        <DialogHeader>
          <DialogTitle>{isNew ? "New article" : "Edit article"}</DialogTitle>
          <DialogDescription>
            {isNew
              ? "Write the article, add a cover and publish it to the blog."
              : "Update the article. Only the fields you change are sent."}
          </DialogDescription>
        </DialogHeader>
        {target === "new" && (
          <BlogEditorForm
            onSavingChange={setSaving}
            onSaved={() => onSaved(true)}
          />
        )}
        {target !== null && target !== "new" && (
          <EditArticleBody
            key={target.id}
            id={target.id}
            onSavingChange={setSaving}
            onSaved={() => onSaved(false)}
          />
        )}
      </DialogContent>
    </Dialog>
  );
}
