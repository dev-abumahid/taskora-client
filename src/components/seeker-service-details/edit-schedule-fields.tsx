import { Input } from "@/components/ui/input";
import { formatSnakeCase } from "@/lib/format";
import { cn } from "cn";
import { Controller, useFormContext, useWatch } from "react-hook-form";
import type { EditServiceValues } from "./edit-service-values";
import { FormField } from "./form-field";
import { OptionSelect } from "./option-select";
import {
  addDays,
  DURATION_DAYS,
  DURATION_OPTIONS,
  FREQUENCY_OPTIONS,
  PERIOD_OPTIONS,
  WEEK_DAYS,
} from "./service-details-utils";

const TIME_OPTIONS = [
  { value: "flexible", label: "Flexible" },
  { value: "specific", label: "Specific Time" },
] as const;

type EditScheduleFieldsProps = {
  /** Earliest start date allowed (the service's current start). */
  minStartDate: string;
};

/** Duration, hours, frequency, days, dates and time of a service. */
export function EditScheduleFields({ minStartDate }: EditScheduleFieldsProps) {
  const {
    control,
    register,
    setValue,
    getValues,
    formState: { errors },
  } = useFormContext<EditServiceValues>();
  const [duration, frequency, isFlexibleTime, startDate] = useWatch({
    control,
    name: ["serviceDuration", "frequency", "isFlexibleTime", "startDate"],
  });
  const longTerm = duration !== "single_task";

  return (
    <>
      <FormField label="Service Duration" required>
        <Controller
          control={control}
          name="serviceDuration"
          render={({ field }) => (
            <OptionSelect
              label="Service Duration"
              value={field.value}
              options={DURATION_OPTIONS}
              onChange={(next) => {
                field.onChange(next);
                if (next !== "single_task") {
                  setValue(
                    "endDate",
                    addDays(getValues("startDate"), DURATION_DAYS[next]),
                  );
                }
              }}
            />
          )}
        />
      </FormField>

      {longTerm && (
        <>
          <div className="grid gap-4 sm:grid-cols-2">
            <FormField
              label="Total Hours"
              htmlFor="edit-total-hours"
              required
              error={errors.totalHours?.message}
            >
              <Input
                id="edit-total-hours"
                inputMode="decimal"
                placeholder="e.g. 8"
                className="h-11"
                aria-invalid={Boolean(errors.totalHours)}
                {...register("totalHours", {
                  validate: (value, values) => {
                    if (values.serviceDuration === "single_task") return true;
                    if (!value.trim()) return "Total hours is required";
                    const hours = Number(value);
                    return (
                      (Number.isFinite(hours) && hours > 0) ||
                      "Enter a valid number of hours"
                    );
                  },
                })}
              />
            </FormField>
            <FormField label="Period" required>
              <Controller
                control={control}
                name="totalHoursPeriod"
                render={({ field }) => (
                  <OptionSelect
                    label="Period"
                    value={field.value}
                    options={PERIOD_OPTIONS}
                    onChange={field.onChange}
                  />
                )}
              />
            </FormField>
          </div>

          <FormField label="Frequency" required>
            <Controller
              control={control}
              name="frequency"
              render={({ field }) => (
                <OptionSelect
                  label="Frequency"
                  value={field.value}
                  options={FREQUENCY_OPTIONS}
                  onChange={field.onChange}
                />
              )}
            />
          </FormField>

          {frequency === "custom" && (
            <Controller
              control={control}
              name="scheduledDays"
              rules={{
                validate: (days, values) =>
                  values.serviceDuration === "single_task" ||
                  values.frequency !== "custom" ||
                  days.length > 0 ||
                  "Please select a scheduled day",
              }}
              render={({ field, fieldState }) => (
                <FormField
                  label="Scheduled Days"
                  required
                  error={fieldState.error?.message}
                >
                  <div
                    role="group"
                    aria-label="Scheduled days"
                    className="flex flex-wrap gap-2"
                  >
                    {WEEK_DAYS.map((day) => {
                      const selected = field.value.includes(day);
                      return (
                        <button
                          key={day}
                          type="button"
                          aria-pressed={selected}
                          onClick={() =>
                            field.onChange(
                              selected
                                ? field.value.filter((other) => other !== day)
                                : [...field.value, day],
                            )
                          }
                          className={cn(
                            "rounded-full border px-3 py-1.5 text-sm transition-colors outline-none focus-visible:ring-2 focus-visible:ring-ring/50",
                            selected
                              ? "border-primary bg-accent font-medium text-primary"
                              : "text-muted-foreground hover:bg-muted",
                          )}
                        >
                          {formatSnakeCase(day)}
                        </button>
                      );
                    })}
                  </div>
                </FormField>
              )}
            />
          )}
        </>
      )}

      <div className="grid gap-4 sm:grid-cols-2">
        <FormField
          label="Start Date"
          htmlFor="edit-start-date"
          required
          error={errors.startDate?.message}
        >
          <Input
            id="edit-start-date"
            type="date"
            min={minStartDate}
            className="h-11"
            {...register("startDate", { required: "Start date is required" })}
          />
        </FormField>
        {longTerm && (
          <FormField
            label="End Date"
            htmlFor="edit-end-date"
            required
            error={errors.endDate?.message}
          >
            <Input
              id="edit-end-date"
              type="date"
              min={startDate}
              className="h-11"
              aria-invalid={Boolean(errors.endDate)}
              {...register("endDate", {
                validate: (value, values) => {
                  if (values.serviceDuration === "single_task") return true;
                  if (!value) return "End date is required";
                  return (
                    value >= values.startDate ||
                    "End date must be on or after the start date"
                  );
                },
              })}
            />
          </FormField>
        )}
      </div>

      <FormField label="Select Time" required>
        <Controller
          control={control}
          name="isFlexibleTime"
          render={({ field }) => (
            <OptionSelect
              label="Time preference"
              value={field.value ? "flexible" : "specific"}
              options={TIME_OPTIONS}
              onChange={(next) => field.onChange(next === "flexible")}
            />
          )}
        />
        {!isFlexibleTime && (
          <div className="grid grid-cols-2 gap-4">
            <label className="flex flex-col gap-1 text-xs text-muted-foreground">
              From
              <Input type="time" className="h-11" {...register("startTime")} />
            </label>
            <label className="flex flex-col gap-1 text-xs text-muted-foreground">
              To
              <Input type="time" className="h-11" {...register("endTime")} />
            </label>
          </div>
        )}
      </FormField>
    </>
  );
}
