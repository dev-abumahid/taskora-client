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
import { useDeleteBlogMutation } from "@/redux/apis/blog.api";
import type { T_blog_article } from "@/types/blog";
import { LoaderCircle } from "lucide-react";

type DeleteBlogDialogProps = {
  article: T_blog_article | null;
  onClose: () => void;
  onDeleted: () => void;
};

/** Confirms, then deletes an article. */
export function DeleteBlogDialog({
  article,
  onClose,
  onDeleted,
}: DeleteBlogDialogProps) {
  const [deleteBlog, { isLoading, error, reset }] = useDeleteBlogMutation();

  const onOpenChange = (open: boolean) => {
    if (open || isLoading) return;
    reset();
    onClose();
  };

  const confirm = async () => {
    if (!article) return;
    const result = await deleteBlog(article.id);
    if ("error" in result) return;
    onDeleted();
    reset();
    onClose();
  };

  return (
    <Dialog open={article !== null} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>Delete article?</DialogTitle>
          <DialogDescription>
            <span className="font-medium text-foreground">
              &ldquo;{article?.title}&rdquo;
            </span>{" "}
            will be removed from the blog.
          </DialogDescription>
        </DialogHeader>
        {error && (
          <p role="alert" className="text-sm text-destructive">
            {getApiErrorMessage(
              error,
              "Could not delete this article. Please try again.",
            )}
          </p>
        )}
        <DialogFooter>
          <DialogClose asChild>
            <Button type="button" variant="outline" disabled={isLoading}>
              Cancel
            </Button>
          </DialogClose>
          <Button
            type="button"
            variant="destructive"
            disabled={isLoading}
            onClick={() => void confirm()}
          >
            {isLoading && <LoaderCircle className="animate-spin" aria-hidden />}
            Delete
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
