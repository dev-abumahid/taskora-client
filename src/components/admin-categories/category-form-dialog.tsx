import { QueryState } from "@/components/shared/query-state";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Skeleton } from "@/components/ui/skeleton";
import {
  useGetAdminCategoryQuery,
  useGetCategorySkillsQuery,
} from "@/redux/apis/admin-category.api";
import type { T_admin_category } from "@/types/admin-category";
import { CategoryForm } from "./category-form";
import { toCategoryFormValues } from "./category-form-values";

/** `null` is closed, `"new"` creates, a category edits it. */
export type CategoryFormTarget = "new" | T_admin_category | null;

type CategoryFormDialogProps = {
  target: CategoryFormTarget;
  onClose: () => void;
};

/** Edit: loads the full category and its skills, then shows the form. */
function EditCategoryBody({
  category,
  onClose,
}: {
  category: T_admin_category;
  onClose: () => void;
}) {
  const details = useGetAdminCategoryQuery(category.id);
  const skills = useGetCategorySkillsQuery(category.id);
  // Only the first load blocks: later skill refetches must not unmount the form.
  const isError =
    !(details.data && skills.data) && (details.isError || skills.isError);
  const isLoading = !(details.data && skills.data) && !isError;

  return (
    <QueryState
      isLoading={isLoading}
      isError={isError}
      isEmpty={false}
      onRetry={() => {
        void details.refetch();
        void skills.refetch();
      }}
      loading={
        <div className="space-y-3" aria-busy="true">
          <Skeleton className="h-10 rounded-lg" />
          <Skeleton className="h-24 rounded-lg" />
          <Skeleton className="h-32 rounded-lg" />
        </div>
      }
      errorMessage="Failed to load category details."
      emptyMessage=""
    >
      {details.data && skills.data && (
        <CategoryForm
          categoryId={category.id}
          defaultValues={toCategoryFormValues(details.data, skills.data)}
          onSaved={onClose}
        />
      )}
    </QueryState>
  );
}

/** Add or edit a category. */
export function CategoryFormDialog({
  target,
  onClose,
}: CategoryFormDialogProps) {
  const isEditing = target !== null && target !== "new";

  return (
    <Dialog open={target !== null} onOpenChange={(open) => !open && onClose()}>
      <DialogContent className="max-h-[90dvh] overflow-y-auto sm:max-w-2xl">
        <DialogHeader>
          <DialogTitle>
            {isEditing ? "Edit Category" : "Add Category"}
          </DialogTitle>
          <DialogDescription>
            {isEditing
              ? "Update the details, skills and media of this category."
              : "Create a category with its services, skills and media."}
          </DialogDescription>
        </DialogHeader>
        {isEditing ? (
          <EditCategoryBody
            key={target.id}
            category={target}
            onClose={onClose}
          />
        ) : (
          target === "new" && (
            <CategoryForm
              defaultValues={toCategoryFormValues()}
              onSaved={onClose}
            />
          )
        )}
      </DialogContent>
    </Dialog>
  );
}
