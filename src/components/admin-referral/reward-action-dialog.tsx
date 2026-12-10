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
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import { formatMoney } from "@/lib/format";
import { cn } from "@/lib/utils";
import { useUpdateRewardStatusMutation } from "@/redux/apis/admin-referral.api";
import type { T_admin_reward, T_reward_action } from "@/types/admin-referral";
import { LoaderCircle } from "lucide-react";
import { useId } from "react";
import { useForm } from "react-hook-form";
import {
  DEFAULT_APPROVAL_REASON,
  REWARD_ACTION_COPY,
} from "./reward-action-copy";

export type T_reward_action_target = {
  reward: T_admin_reward;
  action: T_reward_action;
};

type RewardActionDialogProps = {
  target: T_reward_action_target | null;
  onClose: () => void;
  onDone: (message: string) => void;
};

const TONES: Record<T_reward_action, string> = {
  approve: "border-success/30 bg-success/10",
  hold: "border-warning/30 bg-warning/10",
  reject: "border-destructive/30 bg-destructive/10",
};

/** Confirms approve / hold / reject with an audit note. */
export function RewardActionDialog({
  target,
  onClose,
  onDone,
}: RewardActionDialogProps) {
  const reasonId = useId();
  const [updateStatus, { isLoading, error, reset: resetRequest }] =
    useUpdateRewardStatusMutation();
  const {
    register,
    handleSubmit,
    reset,
    formState: { errors },
  } = useForm<{ reason: string }>({ defaultValues: { reason: "" } });
  const copy = target ? REWARD_ACTION_COPY[target.action] : null;

  const close = () => {
    if (isLoading) return;
    reset();
    resetRequest();
    onClose();
  };

  const submit = handleSubmit(async ({ reason }) => {
    if (!target || !copy) return;
    const note = reason.trim() || DEFAULT_APPROVAL_REASON;
    const result = await updateStatus({
      id: target.reward.id,
      action: target.action,
      reason: note,
    });
    if ("error" in result) return;
    onDone(copy.success);
    close();
  });

  return (
    <Dialog open={target !== null} onOpenChange={(open) => !open && close()}>
      <DialogContent className="sm:max-w-lg">
        {target && copy && (
          <form onSubmit={submit} noValidate className="space-y-4">
            <DialogHeader>
              <DialogTitle>{copy.title}</DialogTitle>
              <DialogDescription>{copy.description}</DialogDescription>
            </DialogHeader>

            <p
              className={cn(
                "rounded-lg border p-3 text-sm text-foreground",
                TONES[target.action],
              )}
            >
              {copy.notice}
            </p>

            <p className="text-sm text-muted-foreground">
              Reward Amount:{" "}
              <span className="font-semibold text-foreground">
                {formatMoney(target.reward.amount, target.reward.currency)}
              </span>{" "}
              · {target.reward.user?.email || "Unknown User"}
            </p>

            <div className="space-y-1.5">
              <label
                htmlFor={reasonId}
                className="text-sm font-medium text-foreground"
              >
                {copy.reasonRequired ? (
                  <>
                    Reason for Action{" "}
                    <span className="text-destructive" aria-hidden>
                      *
                    </span>
                  </>
                ) : (
                  <>
                    Audit Note / Reason{" "}
                    <span className="text-muted-foreground">(Optional)</span>
                  </>
                )}
              </label>
              <Textarea
                id={reasonId}
                rows={3}
                placeholder={copy.placeholder}
                aria-invalid={Boolean(errors.reason)}
                {...register("reason", {
                  validate: (value) =>
                    !copy.reasonRequired ||
                    value.trim() !== "" ||
                    "Please provide a reason to continue.",
                })}
              />
              {errors.reason && (
                <p role="alert" className="text-xs text-destructive">
                  {errors.reason.message}
                </p>
              )}
            </div>

            {error && (
              <p
                role="alert"
                className="rounded-lg border border-destructive/30 bg-destructive/10 px-3 py-2 text-sm text-destructive"
              >
                {getApiErrorMessage(error, "Action failed. Please try again.")}
              </p>
            )}

            <DialogFooter>
              <DialogClose asChild>
                <Button type="button" variant="outline" disabled={isLoading}>
                  Cancel
                </Button>
              </DialogClose>
              <Button
                type="submit"
                variant={target.action === "reject" ? "destructive" : "default"}
                disabled={isLoading}
              >
                {isLoading && (
                  <LoaderCircle className="animate-spin" aria-hidden />
                )}
                {copy.submit}
              </Button>
            </DialogFooter>
          </form>
        )}
      </DialogContent>
    </Dialog>
  );
}
