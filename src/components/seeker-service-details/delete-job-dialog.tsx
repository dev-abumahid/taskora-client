import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog";
import { getApiErrorMessage } from "@/lib/api-error";
import { useDeleteJobMutation } from "@/redux/apis/seeker.api";
import { cn } from "cn";
import { LoaderCircle, Trash2 } from "lucide-react";
import { useState } from "react";

type DeleteJobDialogProps = {
  jobId: string;
  onDeleted: () => void;
  className?: string;
};

/** "Delete Job" with a confirmation (DELETE /jobs/{id}). */
export function DeleteJobDialog({
  jobId,
  onDeleted,
  className,
}: DeleteJobDialogProps) {
  const [open, setOpen] = useState(false);
  const [deleteJob, { isLoading, error, reset }] = useDeleteJobMutation();

  const onOpenChange = (next: boolean) => {
    if (next) reset();
    setOpen(next);
  };

  const confirm = async () => {
    const result = await deleteJob(jobId);
    if ("error" in result) return;
    setOpen(false);
    onDeleted();
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger asChild>
        <Button
          type="button"
          variant="ghost"
          className={cn(
            "h-10 bg-destructive/10 text-destructive hover:bg-destructive/20 hover:text-destructive",
            className,
          )}
        >
          <Trash2 aria-hidden />
          Delete Job
        </Button>
      </DialogTrigger>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>Delete Job</DialogTitle>
          <DialogDescription>
            Are you sure you want to delete this job? This action cannot be
            undone.
          </DialogDescription>
        </DialogHeader>
        {error && (
          <p role="alert" className="text-sm text-destructive">
            {getApiErrorMessage(error, "Could not delete the job.")}
          </p>
        )}
        <DialogFooter>
          <DialogClose asChild>
            <Button type="button" variant="outline">
              No
            </Button>
          </DialogClose>
          <Button
            type="button"
            variant="destructive"
            disabled={isLoading}
            onClick={() => void confirm()}
          >
            {isLoading && <LoaderCircle className="animate-spin" aria-hidden />}
            Yes, Delete
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
