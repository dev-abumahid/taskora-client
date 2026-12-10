import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { getApiErrorMessage } from "@/lib/api-error";
import { useDeleteCategoryMutation } from "@/redux/apis/admin-category.api";
import type { T_admin_category } from "@/types/admin-category";
import { LoaderCircle, Trash2 } from "lucide-react";

type DeleteCategoryDialogProps = {
  category: T_admin_category | null;
  onClose: () => void;
  onDeleted: () => void;
};

/** Confirms, then permanently deletes a category. */
export function DeleteCategoryDialog({
  category,
  onClose,
  onDeleted,
}: DeleteCategoryDialogProps) {
  const [deleteCategory, { isLoading, error, reset }] =
    useDeleteCategoryMutation();

  const onOpenChange = (open: boolean) => {
    if (open) return;
    reset();
    onClose();
  };

  const confirm = async () => {
    if (!category) return;
    const result = await deleteCategory(category.id);
    if ("error" in result) return;
    onDeleted();
    onOpenChange(false);
  };

  return (
    <Dialog open={category !== null} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>Delete Category</DialogTitle>
          <DialogDescription>
            Are you sure you want to delete{" "}
            <span className="font-medium text-foreground">
              &ldquo;{category?.name}&rdquo;
            </span>
            ? It will be permanently removed from the system. This action cannot
            be undone.
          </DialogDescription>
        </DialogHeader>
        {error && (
          <p role="alert" className="text-sm text-destructive">
            {getApiErrorMessage(error, "Could not delete this category.")}
          </p>
        )}
        <DialogFooter>
          <DialogClose asChild>
            <Button type="button" variant="outline">
              Cancel
            </Button>
          </DialogClose>
          <Button
            type="button"
            variant="destructive"
            disabled={isLoading}
            onClick={() => void confirm()}
          >
            {isLoading ? (
              <LoaderCircle className="animate-spin" aria-hidden />
            ) : (
              <Trash2 aria-hidden />
            )}
            Delete Category
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
