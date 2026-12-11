import { Input } from "@/components/ui/input";
import { Controller, useFormContext, useWatch } from "react-hook-form";
import { DaySelector } from "./day-selector";
import { OptionSelect } from "./option-select";
import { PeriodAmountRow } from "./period-amount-row";
import { PostTaskField } from "./post-task-field";
import {
  autoEndDate,
  DURATION_OPTIONS,
  FREQUENCY_OPTIONS,
  isRecurring,
  TIME_MODE_OPTIONS,
  toDateInput,
  type PostTaskFormValues,
} from "./post-task-options";

const INPUT_CLASS = "h-12 bg-card px-3 dark:bg-card";

/** Duration, dates, time, frequency, days and total hours. */
export function ScheduleFields() {
  const {
    control,
    register,
    getValues,
    setValue,
    formState: { errors },
  } = useFormContext<PostTaskFormValues>();
  const [duration, startDate, timeMode, frequency, totalHoursPeriod] = useWatch(
    {
      control,
      name: [
        "serviceDuration",
        "startDate",
        "timeMode",
        "frequency",
        "totalHoursPeriod",
      ],
    },
  );
  const recurring = isRecurring(duration);
  const today = toDateInput(new Date());

  const changeDuration = (value: string) => {
    setValue("serviceDuration", value);
    setValue("endDate", autoEndDate(getValues("startDate"), value));
    setValue("frequency", "daily");
    setValue("selectedDays", []);
    // Recurring jobs need set hours, so switch them to a time slot.
    setValue("timeMode", isRecurring(value) ? "time_slot" : "flexible");
    if (!isRecurring(value)) {
      setValue("startTime", "");
      setValue("endTime", "");
    }
  };

  const startDateField = register("startDate", {
    required: "Please select a start date.",
    onChange: (event: { target: { value: string } }) => {
      const value = event.target.value;
      if (isRecurring(getValues("serviceDuration"))) {
        setValue("endDate", autoEndDate(value, getValues("serviceDuration")));
      }
    },
  });

  return (
    <>
      <PostTaskField
        label="Service Duration"
        required
        htmlFor="post-task-duration"
      >
        <OptionSelect
          id="post-task-duration"
          value={duration}
          options={DURATION_OPTIONS}
          onChange={changeDuration}
        />
      </PostTaskField>

      {recurring ? (
        <div className="grid gap-6 sm:grid-cols-2 sm:gap-4">
          <PostTaskField
            label="Start Date"
            required
            htmlFor="post-task-start-date"
            error={errors.startDate?.message}
          >
            <Input
              id="post-task-start-date"
              type="date"
              min={today}
              aria-invalid={Boolean(errors.startDate)}
              className={INPUT_CLASS}
              {...startDateField}
            />
          </PostTaskField>
          <PostTaskField
            label="End Date"
            required
            htmlFor="post-task-end-date"
            error={errors.endDate?.message}
          >
            <Input
              id="post-task-end-date"
              type="date"
              min={startDate || today}
              aria-invalid={Boolean(errors.endDate)}
              className={INPUT_CLASS}
              {...register("endDate", {
                validate: (value, values) =>
                  !isRecurring(values.serviceDuration) ||
                  !!value ||
                  "Please select an end date.",
              })}
            />
          </PostTaskField>
        </div>
      ) : (
        <PostTaskField
          label="Select Date"
          required
          htmlFor="post-task-start-date"
          error={errors.startDate?.message}
        >
          <Input
            id="post-task-start-date"
            type="date"
            min={today}
            aria-invalid={Boolean(errors.startDate)}
            className={INPUT_CLASS}
            {...startDateField}
          />
        </PostTaskField>
      )}

      <PostTaskField
        label="Select Time"
        required
        htmlFor="post-task-time-mode"
        error={errors.startTime?.message}
      >
        <OptionSelect
          id="post-task-time-mode"
          value={timeMode}
          options={TIME_MODE_OPTIONS}
          onChange={(value) => {
            setValue("timeMode", value);
            setValue("startTime", "");
            setValue("endTime", "");
          }}
        />
        {timeMode === "time_slot" && (
          <div className="mt-1.5 flex items-center gap-3 sm:gap-4">
            <Input
              type="time"
              aria-label="Start time"
              aria-invalid={Boolean(errors.startTime)}
              className={INPUT_CLASS}
              {...register("startTime", {
                validate: (value, values) =>
                  values.timeMode !== "time_slot" ||
                  (!!value && !!values.endTime) ||
                  "Please select both start and end times.",
              })}
            />
            <span className="text-sm text-muted-foreground">To</span>
            <Input
              type="time"
              aria-label="End time"
              aria-invalid={Boolean(errors.startTime)}
              className={INPUT_CLASS}
              {...register("endTime", {
                deps: ["startTime"],
              })}
            />
          </div>
        )}
      </PostTaskField>

      {recurring && (
        <>
          <PostTaskField
            label="Frequency"
            required
            htmlFor="post-task-frequency"
          >
            <OptionSelect
              id="post-task-frequency"
              value={frequency}
              options={FREQUENCY_OPTIONS}
              onChange={(value) => {
                setValue("frequency", value);
                setValue("selectedDays", []);
              }}
            />
          </PostTaskField>

          {frequency === "custom" && (
            <PostTaskField
              label="Days"
              required
              error={errors.selectedDays?.message}
            >
              <Controller
                control={control}
                name="selectedDays"
                rules={{
                  validate: (value, values) =>
                    !isRecurring(values.serviceDuration) ||
                    values.frequency !== "custom" ||
                    value.length > 0 ||
                    "Please select at least one day.",
                }}
                render={({ field }) => (
                  <DaySelector value={field.value} onChange={field.onChange} />
                )}
              />
            </PostTaskField>
          )}

          <PostTaskField
            label="Total Hours"
            required
            htmlFor="post-task-total-hours"
            error={errors.totalHours?.message}
          >
            <Controller
              control={control}
              name="totalHours"
              rules={{
                validate: (value, values) =>
                  !isRecurring(values.serviceDuration) ||
                  !Number.isNaN(Number.parseFloat(value)) ||
                  "Please enter a valid total hours amount.",
              }}
              render={({ field, fieldState }) => (
                <PeriodAmountRow
                  id="post-task-total-hours"
                  label="Total hours"
                  period={totalHoursPeriod}
                  onPeriodChange={(value) =>
                    setValue("totalHoursPeriod", value)
                  }
                  amount={field.value}
                  onAmountChange={field.onChange}
                  placeholder="16 hours"
                  invalid={fieldState.invalid}
                />
              )}
            />
          </PostTaskField>
        </>
      )}
    </>
  );
}
