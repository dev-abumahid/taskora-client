import { Input } from "@/components/ui/input";
import { Controller, useFormContext, useWatch } from "react-hook-form";
import { DecimalInput } from "./decimal-input";
import { PeriodAmountRow } from "./period-amount-row";
import { PhotoUploadSection } from "./photo-upload-section";
import { PostTaskField } from "./post-task-field";
import { isRecurring, type PostTaskFormValues } from "./post-task-options";

/** Validators.budget from the Flutter app. */
function validateBudget(value: string) {
  if (!value.trim()) return "Budget is required.";
  if (Number.isNaN(Number.parseFloat(value))) {
    return "Please enter a valid Budget amount.";
  }
  return true;
}

/** Budget (per period when recurring), location and photos. */
export function BudgetLocationFields() {
  const {
    control,
    register,
    setValue,
    formState: { errors },
  } = useFormContext<PostTaskFormValues>();
  const [duration, budgetPeriod] = useWatch({
    control,
    name: ["serviceDuration", "budgetPeriod"],
  });

  return (
    <>
      <PostTaskField
        label="Budget"
        required
        htmlFor="post-task-budget"
        error={errors.budget?.message}
      >
        <Controller
          control={control}
          name="budget"
          rules={{ validate: validateBudget }}
          render={({ field, fieldState }) =>
            isRecurring(duration) ? (
              <PeriodAmountRow
                id="post-task-budget"
                label="Budget"
                period={budgetPeriod}
                onPeriodChange={(value) => setValue("budgetPeriod", value)}
                amount={field.value}
                onAmountChange={field.onChange}
                placeholder="$120"
                invalid={fieldState.invalid}
              />
            ) : (
              <DecimalInput
                id="post-task-budget"
                value={field.value}
                onChange={field.onChange}
                onBlur={field.onBlur}
                placeholder="$120"
                aria-invalid={fieldState.invalid}
              />
            )
          }
        />
      </PostTaskField>

      <PostTaskField
        label="Location"
        required
        htmlFor="post-task-location"
        error={errors.location?.message}
      >
        <Input
          id="post-task-location"
          placeholder="e.g. Surry Hills, NSW"
          autoComplete="address-level2"
          aria-invalid={Boolean(errors.location)}
          className="h-12 bg-card px-3 dark:bg-card"
          {...register("location", {
            validate: (value) => !!value.trim() || "Please enter the location.",
          })}
        />
      </PostTaskField>

      <PostTaskField label="Photos">
        <Controller
          control={control}
          name="photos"
          render={({ field }) => (
            <PhotoUploadSection
              photos={field.value}
              onChange={field.onChange}
            />
          )}
        />
      </PostTaskField>
    </>
  );
}
