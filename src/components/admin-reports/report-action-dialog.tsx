import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import type { T_report_action } from "@/types/admin-report";
import { LoaderCircle } from "lucide-react";
import { useForm } from "react-hook-form";
import { REPORT_ACTIONS } from "./report-tabs";
import { useReportAction } from "./use-report-action";

type ReportActionDialogProps = {
  reportId: string;
  action: T_report_action | null;
  onClose: () => void;
  /** Called after the decision was saved. */
  onDone: () => void;
};

/** Asks for the reason / message, then rejects, warns or suspends. */
export function ReportActionDialog({
  reportId,
  action,
  onClose,
  onDone,
}: ReportActionDialogProps) {
  const { trigger, state } = useReportAction(action);
  const {
    register,
    handleSubmit,
    reset,
    formState: { errors },
  } = useForm<{ message: string }>({ defaultValues: { message: "" } });
  const copy = action ? REPORT_ACTIONS[action] : null;

  const close = () => {
    if (state.isLoading) return;
    reset();
    state.reset();
    onClose();
  };

  const submit = handleSubmit(async ({ message }) => {
    const result = await trigger({ id: reportId, message: message.trim() });
    if ("error" in result) return;
    reset();
    onDone();
  });

  return (
    <Dialog open={action !== null} onOpenChange={(open) => !open && close()}>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>{copy?.title}</DialogTitle>
        </DialogHeader>
        <form onSubmit={submit} noValidate className="space-y-4">
          <div className="space-y-2">
            <label
              htmlFor="report-action-message"
              className="text-sm font-medium text-foreground"
            >
              {copy?.label}
            </label>
            <Textarea
              id="report-action-message"
              rows={4}
              placeholder="Write a reason..."
              aria-invalid={Boolean(errors.message)}
              aria-describedby={
                errors.message ? "report-action-error" : undefined
              }
              {...register("message", {
                validate: (value) =>
                  Boolean(value.trim()) || "Please write a message.",
              })}
            />
            {errors.message && (
              <p id="report-action-error" className="text-xs text-destructive">
                {errors.message.message}
              </p>
            )}
          </div>
          {state.error && (
            <p role="alert" className="text-sm text-destructive">
              {getApiErrorMessage(state.error, "Something went wrong")}
            </p>
          )}
          <DialogFooter>
            <DialogClose asChild>
              <Button
                type="button"
                variant="outline"
                disabled={state.isLoading}
              >
                Go Back
              </Button>
            </DialogClose>
            <Button
              type="submit"
              variant={copy?.destructive ? "destructive" : "default"}
              disabled={state.isLoading}
            >
              {state.isLoading && (
                <LoaderCircle className="animate-spin" aria-hidden />
              )}
              {copy?.submit}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
