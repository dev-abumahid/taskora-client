import { YesNoField } from "@/components/seeker-requests/yes-no-field";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useCreateJobContractMutation,
  useSelectBidMutation,
} from "@/redux/apis/seeker.api";
import type { T_payment_frequency } from "@/types/seeker";
import { Controller, useForm } from "react-hook-form";
import { calculateContractInstallment } from "./bid-helpers";

type ContractFormValues = {
  paymentFrequency: T_payment_frequency | "";
  depositAmount: string;
  earlyTermination: "yes" | "no" | "";
  confidentialityClause: "yes";
  hasAdditionalClause: "yes" | "no";
  additionalClause: string;
};

type AcceptOfferContractStepProps = {
  jobId: string;
  /** The accepted offer, split into installments for the deposit. */
  offerPrice: number;
  /** e.g. "3_months" or "3 months". */
  serviceDuration?: string;
  /** Selected first when given; leave out once a bid is already selected. */
  bidId?: string;
  onBack: () => void;
  backLabel?: string;
  onSuccess: (depositAmount: number) => void;
};

/** Long-term contract terms form (AcceptBidOfferContractDialog in Flutter). */
export function AcceptOfferContractStep({
  jobId,
  offerPrice,
  serviceDuration,
  bidId,
  onBack,
  backLabel = "Back",
  onSuccess,
}: AcceptOfferContractStepProps) {
  const [selectBid, { isLoading: isSelecting }] = useSelectBidMutation();
  const [createContract, { isLoading: isCreating, error }] =
    useCreateJobContractMutation();

  const {
    register,
    control,
    watch,
    setValue,
    handleSubmit,
    formState: { errors },
  } = useForm<ContractFormValues>({
    defaultValues: {
      paymentFrequency: "",
      depositAmount: "",
      earlyTermination: "",
      confidentialityClause: "yes",
      hasAdditionalClause: "no",
      additionalClause: "",
    },
  });

  const hasAdditionalClause = watch("hasAdditionalClause") === "yes";
  const isSubmitting = isSelecting || isCreating;

  const onSubmit = async (values: ContractFormValues) => {
    if (!values.paymentFrequency || !values.earlyTermination) return;

    if (bidId) {
      try {
        await selectBid({ jobId, bidId }).unwrap();
      } catch (err) {
        const msg = getApiErrorMessage(
          err as Parameters<typeof getApiErrorMessage>[0],
          "",
        );
        if (!msg.toLowerCase().includes("already been selected")) {
          return;
        }
      }
    }

    const depositAmount = Number.parseFloat(values.depositAmount) || 0;

    try {
      await createContract({
        jobId,
        depositAmount,
        paymentFrequency: values.paymentFrequency,
        earlyTermination: values.earlyTermination === "yes",
        confidentialityClause: values.confidentialityClause === "yes",
        additionalClause:
          values.hasAdditionalClause === "yes"
            ? values.additionalClause.trim()
            : "",
      }).unwrap();

      onSuccess(depositAmount);
    } catch {
      // Displayed via `error` state below.
    }
  };

  return (
    <form onSubmit={handleSubmit(onSubmit)} className="flex flex-col gap-4">
      <div className="flex flex-col gap-1.5">
        <label className="text-sm font-medium text-foreground">
          You have to pay a deposit to provider before work commences
        </label>
        <Input
          readOnly
          placeholder="Select payment frequency to calculate"
          className="bg-muted"
          {...register("depositAmount", {
            required: "Please select a payment frequency",
          })}
        />
      </div>

      <div className="flex flex-col gap-1.5">
        <label className="text-sm font-medium text-foreground">
          How the provider will be paid?
        </label>
        <Controller
          name="paymentFrequency"
          control={control}
          rules={{ required: "Please select how the provider will be paid" }}
          render={({ field }) => (
            <Select
              value={field.value}
              onValueChange={(value: T_payment_frequency) => {
                field.onChange(value);
                const installment = calculateContractInstallment(
                  offerPrice,
                  serviceDuration,
                  value,
                );
                setValue("depositAmount", installment.toFixed(2), {
                  shouldValidate: true,
                });
              }}
            >
              <SelectTrigger>
                <SelectValue placeholder="Select frequency" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="weekly">Weekly</SelectItem>
                <SelectItem value="fortnightly">Fortnightly</SelectItem>
                <SelectItem value="monthly">Monthly</SelectItem>
              </SelectContent>
            </Select>
          )}
        />
        {errors.paymentFrequency && (
          <p className="text-xs text-destructive">
            {errors.paymentFrequency.message}
          </p>
        )}
        <p className="text-xs font-medium text-primary">
          Any late payments will incur interest at a rate of x% per year on the
          amount still owing.
        </p>
      </div>

      <div className="flex flex-col gap-1">
        <YesNoField
          legend="Can either party end the contract early?"
          registration={register("earlyTermination", {
            required: "Please select Yes or No",
          })}
        />
        {errors.earlyTermination && (
          <p className="text-xs text-destructive">
            {errors.earlyTermination.message}
          </p>
        )}
        <p className="text-xs font-medium text-primary">
          If either party wants to end the contract early, written notice of 14
          days must be given.
        </p>
      </div>

      <fieldset className="flex flex-col gap-2">
        <legend className="mb-1 text-sm font-medium text-foreground">
          Will the Provider have a duty to not reveal confidential seeker
          information?
        </legend>
        <label className="flex cursor-pointer items-center gap-2 text-sm text-foreground">
          <input
            type="radio"
            value="yes"
            className="size-4 accent-primary"
            {...register("confidentialityClause")}
          />
          Yes, definitely
        </label>
      </fieldset>

      <YesNoField
        legend="Do you want to include any additional information?"
        registration={register("hasAdditionalClause")}
      />

      {hasAdditionalClause && (
        <Textarea
          rows={3}
          placeholder="Write additional clause"
          {...register("additionalClause", {
            required: "Please enter the additional clause",
          })}
        />
      )}
      {errors.additionalClause && (
        <p className="text-xs text-destructive">
          {errors.additionalClause.message}
        </p>
      )}

      {error && (
        <p role="alert" className="text-sm text-destructive">
          {getApiErrorMessage(
            error as Parameters<typeof getApiErrorMessage>[0],
            "Failed to generate contract.",
          )}
        </p>
      )}

      <div className="flex items-center justify-end gap-2 pt-2">
        <Button
          type="button"
          variant="outline"
          onClick={onBack}
          disabled={isSubmitting}
        >
          {backLabel}
        </Button>
        <Button type="submit" disabled={isSubmitting}>
          {isSubmitting ? "Generating..." : "Generate Contract"}
        </Button>
      </div>
    </form>
  );
}
