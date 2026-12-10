import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Separator } from "@/components/ui/separator";
import { Textarea } from "@/components/ui/textarea";
import type { T_job_my_bid } from "@/types/provider";
import { cn } from "cn";
import {
  ArrowRight,
  CircleAlert,
  CircleCheck,
  LoaderCircle,
} from "lucide-react";
import { useForm } from "react-hook-form";
import { usePlaceBid } from "./use-place-bid";

type BidFormProps = {
  jobId: string;
  myBid?: T_job_my_bid | null;
};

type BidFormValues = {
  amount: string;
  message: string;
};

const AMOUNT_PATTERN = /^\d+(\.\d{1,2})?$/;

/** "Make a Bid" / "Update Bid": amount and a message to the client. */
export function BidForm({ jobId, myBid }: BidFormProps) {
  const { placeBid, isUpdate, isSubmitting, feedback } = usePlaceBid(
    jobId,
    myBid,
  );
  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<BidFormValues>({
    defaultValues: { amount: myBid ? String(myBid.price) : "", message: "" },
  });

  const onSubmit = handleSubmit((values) =>
    placeBid({ price: Number(values.amount), message: values.message.trim() }),
  );

  return (
    <form
      onSubmit={onSubmit}
      noValidate
      className="flex flex-col gap-4 rounded-xl border bg-muted/40 p-5"
    >
      <h2 className="text-lg font-bold text-foreground">
        {isUpdate ? "Update Bid" : "Make a Bid"}
      </h2>
      <Separator />

      <div className="flex flex-col gap-1.5">
        <label
          htmlFor="bid-amount"
          className="text-sm font-medium text-muted-foreground"
        >
          Your Bid Amount
        </label>
        <Input
          id="bid-amount"
          inputMode="decimal"
          placeholder="e.g. $125"
          aria-invalid={Boolean(errors.amount)}
          aria-describedby={errors.amount ? "bid-amount-error" : undefined}
          className="h-11 bg-background"
          {...register("amount", {
            setValueAs: (value: string) => value.trim(),
            required: "Bid amount is required.",
            pattern: {
              value: AMOUNT_PATTERN,
              message: "Please enter a valid bid amount.",
            },
          })}
        />
        {errors.amount && (
          <p id="bid-amount-error" className="text-xs text-destructive">
            {errors.amount.message}
          </p>
        )}
      </div>

      <div className="flex flex-col gap-1.5">
        <label
          htmlFor="bid-message"
          className="text-sm font-medium text-muted-foreground"
        >
          Message to Client
        </label>
        <Textarea
          id="bid-message"
          rows={4}
          placeholder="Write a message..."
          aria-invalid={Boolean(errors.message)}
          aria-describedby={errors.message ? "bid-message-error" : undefined}
          className="bg-background"
          {...register("message", {
            validate: (value) =>
              value.trim() !== "" || "Please enter a message",
          })}
        />
        {errors.message && (
          <p id="bid-message-error" className="text-xs text-destructive">
            {errors.message.message}
          </p>
        )}
      </div>

      {feedback && (
        <p
          role={feedback.type === "error" ? "alert" : "status"}
          className={cn(
            "flex items-start gap-2 rounded-lg px-3 py-2 text-sm",
            feedback.type === "error"
              ? "bg-destructive/10 text-destructive"
              : "bg-success/10 text-success",
          )}
        >
          {feedback.type === "error" ? (
            <CircleAlert className="mt-0.5 size-4 shrink-0" aria-hidden />
          ) : (
            <CircleCheck className="mt-0.5 size-4 shrink-0" aria-hidden />
          )}
          {feedback.message}
        </p>
      )}

      <Button
        type="submit"
        disabled={isSubmitting}
        className="h-11 font-semibold"
      >
        {isSubmitting && <LoaderCircle className="animate-spin" aria-hidden />}
        {isUpdate ? "Update Bid" : "Submit Bid"}
        {!isSubmitting && <ArrowRight aria-hidden />}
      </Button>
    </form>
  );
}
