import { QueryState } from "@/components/shared/query-state";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetAdminCategoryQuery } from "@/redux/apis/admin-category.api";
import { CategoryChipList } from "./category-chip-list";
import { CategoryImage } from "./category-image";
import { CategoryMediaPreview } from "./category-media-preview";

type CategoryDetailDialogProps = {
  categoryId: string | null;
  onClose: () => void;
};

const dateTime = new Intl.DateTimeFormat("en-AU", {
  dateStyle: "medium",
  timeStyle: "short",
});

const formatDateTime = (value?: string) => {
  const date = value ? new Date(value) : null;
  return date && !Number.isNaN(date.getTime()) ? dateTime.format(date) : "-";
};

/** Loads one category (GET /categories/:id) and shows everything about it. */
export function CategoryDetailDialog({
  categoryId,
  onClose,
}: CategoryDetailDialogProps) {
  const { data, isLoading, isError, refetch } = useGetAdminCategoryQuery(
    categoryId ?? "",
    { skip: !categoryId },
  );
  // Ignore a cached category from a previous open.
  const category = data?.id === categoryId ? data : undefined;

  return (
    <Dialog
      open={categoryId !== null}
      onOpenChange={(open) => !open && onClose()}
    >
      <DialogContent className="max-h-[90dvh] overflow-y-auto sm:max-w-xl">
        <DialogHeader>
          <DialogTitle>Category Details</DialogTitle>
        </DialogHeader>

        <QueryState
          isLoading={isLoading || (!category && !isError)}
          isError={isError}
          isEmpty={!category}
          onRetry={refetch}
          loading={
            <div className="space-y-3" aria-busy="true">
              <Skeleton className="h-20 rounded-xl" />
              <Skeleton className="h-16 rounded-xl" />
              <Skeleton className="h-16 rounded-xl" />
            </div>
          }
          errorMessage="We couldn't load this category."
          emptyMessage="No details found."
        >
          {category && (
            <div className="space-y-5">
              <div className="flex items-center gap-4 rounded-xl border bg-muted/40 p-4">
                <CategoryImage
                  url={category.iconUrl}
                  alt={category.name}
                  className="size-14 shrink-0 rounded-lg object-cover"
                  iconClassName="size-6"
                />
                <div className="min-w-0 space-y-1">
                  <div className="flex flex-wrap items-center gap-2">
                    <p className="text-base font-bold text-foreground">
                      {category.name}
                    </p>
                    {category.mcc && (
                      <Badge variant="secondary" className="font-mono">
                        MCC: {category.mcc}
                      </Badge>
                    )}
                  </div>
                  <p className="font-mono text-xs break-all text-muted-foreground">
                    ID: {category.id}
                  </p>
                </div>
              </div>

              <CategoryChipList
                title="Services"
                items={category.services}
                emptyMessage="No services specified"
              />
              <CategoryChipList
                title="Skills"
                items={category.skills}
                emptyMessage="No skills specified"
              />
              <CategoryMediaPreview category={category} />

              <div className="flex flex-col gap-1 border-t pt-3 text-xs text-muted-foreground sm:flex-row sm:justify-between">
                <span>Created: {formatDateTime(category.createdAt)}</span>
                <span>Updated: {formatDateTime(category.updatedAt)}</span>
              </div>
            </div>
          )}
        </QueryState>

        <DialogFooter>
          <DialogClose asChild>
            <Button type="button" variant="outline">
              Close
            </Button>
          </DialogClose>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
