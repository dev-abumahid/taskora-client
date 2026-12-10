import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@/components/ui/popover";
import { cn } from "cn";
import { CalendarDays, X } from "lucide-react";
import { useState } from "react";
import { useForm } from "react-hook-form";
import {
  datePresets,
  formatRange,
  toDay,
  type T_date_range,
} from "./date-range";

type DateRangeFilterProps = {
  value: T_date_range | null;
  onChange: (range: T_date_range | null) => void;
};

/** "Filter by Date": quick presets or a custom from / to range. */
export function DateRangeFilter({ value, onChange }: DateRangeFilterProps) {
  const [open, setOpen] = useState(false);
  const {
    register,
    handleSubmit,
    reset,
    getValues,
    formState: { errors },
  } = useForm<T_date_range>({
    values: value ?? { from: "", to: "" },
  });

  const apply = (range: T_date_range | null) => {
    onChange(range);
    setOpen(false);
  };

  return (
    <Popover open={open} onOpenChange={setOpen}>
      <PopoverTrigger asChild>
        <Button
          variant="outline"
          className={cn(
            "w-full justify-start font-normal sm:w-auto",
            value && "border-primary text-primary",
          )}
        >
          <CalendarDays data-icon="inline-start" />
          {value ? formatRange(value) : "Filter by Date"}
        </Button>
      </PopoverTrigger>
      <PopoverContent align="start" className="flex w-80 flex-col gap-4">
        <p className="text-sm font-semibold text-foreground">
          Filter by Date Range
        </p>
        <div className="flex flex-col gap-2">
          <p className="text-xs font-semibold text-muted-foreground">
            QUICK PRESETS
          </p>
          <div className="flex flex-wrap gap-2">
            {datePresets().map((preset) => (
              <Button
                key={preset.label}
                type="button"
                variant="outline"
                size="sm"
                className="rounded-full"
                onClick={() => apply(preset.range)}
              >
                {preset.label}
              </Button>
            ))}
          </div>
        </div>
        <form
          noValidate
          onSubmit={handleSubmit(apply)}
          className="flex flex-col gap-3"
        >
          <p className="text-xs font-semibold text-muted-foreground">
            CUSTOM DATE RANGE
          </p>
          <div className="grid grid-cols-2 gap-2">
            <label className="flex flex-col gap-1 text-xs text-muted-foreground">
              From
              <Input
                type="date"
                max={toDay(new Date())}
                aria-invalid={Boolean(errors.from)}
                {...register("from", { required: true })}
              />
            </label>
            <label className="flex flex-col gap-1 text-xs text-muted-foreground">
              To
              <Input
                type="date"
                max={toDay(new Date())}
                aria-invalid={Boolean(errors.to)}
                {...register("to", {
                  required: true,
                  validate: (to) => to >= getValues("from"),
                })}
              />
            </label>
          </div>
          {(errors.from || errors.to) && (
            <p role="alert" className="text-xs text-destructive">
              Pick a start date and an end date on or after it.
            </p>
          )}
          <div className="flex justify-between gap-2">
            <Button
              type="button"
              variant="ghost"
              size="sm"
              disabled={!value}
              onClick={() => {
                reset({ from: "", to: "" });
                apply(null);
              }}
            >
              <X data-icon="inline-start" />
              Clear Filter
            </Button>
            <Button type="submit" size="sm">
              Apply Filter
            </Button>
          </div>
        </form>
      </PopoverContent>
    </Popover>
  );
}
