import { Button } from "@/components/ui/button";
import { Eye, Pencil, Trash2 } from "lucide-react";

type CategoryRowActionsProps = {
  name: string;
  onView: () => void;
  onEdit: () => void;
  onDelete: () => void;
};

/** View details, edit and delete buttons for one category. */
export function CategoryRowActions({
  name,
  onView,
  onEdit,
  onDelete,
}: CategoryRowActionsProps) {
  return (
    <div className="flex items-center gap-1">
      <Button
        type="button"
        variant="ghost"
        size="icon-sm"
        aria-label={`View ${name}`}
        title="View category details"
        className="text-primary hover:bg-primary/10 hover:text-primary"
        onClick={onView}
      >
        <Eye />
      </Button>
      <Button
        type="button"
        variant="ghost"
        size="icon-sm"
        aria-label={`Edit ${name}`}
        title="Edit category"
        onClick={onEdit}
      >
        <Pencil />
      </Button>
      <Button
        type="button"
        variant="ghost"
        size="icon-sm"
        aria-label={`Delete ${name}`}
        title="Delete category"
        className="text-destructive hover:bg-destructive/10 hover:text-destructive"
        onClick={onDelete}
      >
        <Trash2 />
      </Button>
    </div>
  );
}
