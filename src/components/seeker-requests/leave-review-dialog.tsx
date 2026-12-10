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
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import { useLeaveJobReviewMutation } from "@/redux/apis/seeker.api";
import { LoaderCircle } from "lucide-react";
import { useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { StarRatingInput } from "./star-rating-input";
import { YesNoField } from "./yes-no-field";

type ReviewValues = {
  deliveredOnBudget: "yes" | "no" | "";
  deliveredOnTime: "yes" | "no" | "";
  rating: number;
  comment: string;
};

const DEFAULT_VALUES: ReviewValues = {
  deliveredOnBudget: "",
  deliveredOnTime: "",
  rating: 5,
  comment: "",
};

type LeaveReviewDialogProps = {
  jobId: string;
  providerName: string;
  serviceName: string;
};

/** "Leave a Review" button and its dialog (POST /reviews). */
export function LeaveReviewDialog({
  jobId,
  providerName,
  serviceName,
}: LeaveReviewDialogProps) {
  const [open, setOpen] = useState(false);
  const [leaveReview, { isLoading, error, reset: resetMutation }] =
    useLeaveJobReviewMutation();
  const {
    control,
    register,
    handleSubmit,
    reset,
    formState: { errors },
  } = useForm<ReviewValues>({ defaultValues: DEFAULT_VALUES });

  const onOpenChange = (next: boolean) => {
    if (next) {
      reset(DEFAULT_VALUES);
      resetMutation();
    }
    setOpen(next);
  };

  const onSubmit = handleSubmit(async (values) => {
    const result = await leaveReview({
      jobId,
      rating: values.rating,
      deliveredOnBudget: values.deliveredOnBudget === "yes",
      deliveredOnTime: values.deliveredOnTime === "yes",
      comment: values.comment.trim(),
    });
    if (!("error" in result)) setOpen(false);
  });

  const unanswered = errors.deliveredOnBudget || errors.deliveredOnTime;

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger asChild>
        <Button
          type="button"
          variant="outline"
          className="relative z-10 h-11 w-full font-semibold sm:w-45"
        >
          Leave a Review
        </Button>
      </DialogTrigger>
      <DialogContent className="max-h-[90dvh] overflow-y-auto sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>Leave A Review</DialogTitle>
          <DialogDescription>
            Rate{" "}
            <span className="font-medium text-primary">{providerName}</span> for
            the project{" "}
            <span className="font-medium text-primary">{serviceName}</span>
          </DialogDescription>
        </DialogHeader>

        <form
          id={`review-${jobId}`}
          onSubmit={(event) => void onSubmit(event)}
          className="flex flex-col gap-5"
        >
          <YesNoField
            legend="Was this delivered on budget?"
            registration={register("deliveredOnBudget", { required: true })}
          />
          <YesNoField
            legend="Was this delivered on time?"
            registration={register("deliveredOnTime", { required: true })}
          />
          <div className="flex flex-col gap-2">
            <span className="text-sm font-medium text-foreground">
              Your Rating
            </span>
            <Controller
              control={control}
              name="rating"
              render={({ field }) => (
                <StarRatingInput
                  value={field.value}
                  onChange={field.onChange}
                />
              )}
            />
          </div>
          <label className="flex flex-col gap-2">
            <span className="sr-only">Comment</span>
            <Textarea
              rows={4}
              placeholder="Comment..."
              className="min-h-24"
              {...register("comment")}
            />
          </label>

          {(unanswered || error) && (
            <p role="alert" className="text-sm text-destructive">
              {unanswered
                ? "Please answer both questions."
                : getApiErrorMessage(error, "Could not submit your review.")}
            </p>
          )}
        </form>

        <DialogFooter className="gap-3 sm:gap-3">
          <DialogClose asChild>
            <Button type="button" variant="outline" className="h-11 sm:flex-1">
              Cancel
            </Button>
          </DialogClose>
          <Button
            type="submit"
            form={`review-${jobId}`}
            disabled={isLoading}
            className="h-11 sm:flex-1"
          >
            {isLoading && <LoaderCircle className="animate-spin" aria-hidden />}
            Leave A Review
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
