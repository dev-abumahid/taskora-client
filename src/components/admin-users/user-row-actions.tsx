import { Button } from "@/components/ui/button";
import { Eye, UserCheck, UserX } from "lucide-react";

type UserRowActionsProps = {
  name: string;
  status: string;
  onView: () => void;
  onToggleStatus: () => void;
};

/** View, plus deactivate / reactivate for active or inactive accounts. */
export function UserRowActions({
  name,
  status,
  onView,
  onToggleStatus,
}: UserRowActionsProps) {
  const isActive = status === "active";
  const canToggle = isActive || status === "inactive";

  return (
    <div className="flex items-center gap-1">
      <Button
        type="button"
        variant="ghost"
        size="icon-sm"
        aria-label={`View ${name}`}
        onClick={onView}
      >
        <Eye />
      </Button>
      {canToggle && (
        <Button
          type="button"
          variant="ghost"
          size="icon-sm"
          aria-label={`${isActive ? "Deactivate" : "Reactivate"} ${name}`}
          className={
            isActive
              ? "text-destructive hover:bg-destructive/10 hover:text-destructive"
              : "text-success hover:bg-success/10 hover:text-success"
          }
          onClick={onToggleStatus}
        >
          {isActive ? <UserX /> : <UserCheck />}
        </Button>
      )}
    </div>
  );
}
