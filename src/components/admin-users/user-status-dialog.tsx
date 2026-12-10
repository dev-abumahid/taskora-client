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
import {
  useDeactivateUserMutation,
  useReactivateUserMutation,
} from "@/redux/apis/admin.api";
import { LoaderCircle } from "lucide-react";

export type StatusChangeTarget = {
  id: string;
  name: string;
  /** Deactivate when active, else reactivate. */
  isActive: boolean;
};

type UserStatusDialogProps = {
  target: StatusChangeTarget | null;
  onClose: () => void;
};

/** Confirms, then deactivates or reactivates a seeker / provider account. */
export function UserStatusDialog({ target, onClose }: UserStatusDialogProps) {
  const [deactivate, deactivateState] = useDeactivateUserMutation();
  const [reactivate, reactivateState] = useReactivateUserMutation();
  const state = target?.isActive ? deactivateState : reactivateState;
  const action = target?.isActive ? "Deactivate" : "Reactivate";

  const onOpenChange = (open: boolean) => {
    if (open) return;
    deactivateState.reset();
    reactivateState.reset();
    onClose();
  };

  const confirm = async () => {
    if (!target) return;
    const result = await (target.isActive ? deactivate : reactivate)(target.id);
    if (!("error" in result)) onOpenChange(false);
  };

  return (
    <Dialog open={target !== null} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>{action} User</DialogTitle>
          <DialogDescription>
            Are you sure you want to {action.toLowerCase()} the account for{" "}
            <span className="font-medium text-foreground">{target?.name}</span>?
            This action can be reversed later.
          </DialogDescription>
        </DialogHeader>
        {state.error && (
          <p role="alert" className="text-sm text-destructive">
            {getApiErrorMessage(
              state.error,
              `Could not ${action.toLowerCase()} this user.`,
            )}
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
            variant={target?.isActive ? "destructive" : "default"}
            disabled={state.isLoading}
            onClick={() => void confirm()}
          >
            {state.isLoading && (
              <LoaderCircle className="animate-spin" aria-hidden />
            )}
            {action}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
