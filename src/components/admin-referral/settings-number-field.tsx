import { Input } from "@/components/ui/input";
import { cn } from "@/lib/utils";
import { useId } from "react";
import { useFormContext, type FieldPath } from "react-hook-form";
import type { SettingsFormValues } from "./settings-form-values";

type NumberFieldName = Exclude<
  FieldPath<SettingsFormValues>,
  "enabled" | "unlimitedReferrals" | "withdrawalEnabled"
>;

type SettingsNumberFieldProps = {
  name: NumberFieldName;
  label: string;
  helper: string;
  placeholder: string;
  prefix?: string;
  suffix?: string;
  /** Whole numbers only (days, counts). */
  integer?: boolean;
  min?: number;
  max?: number;
  /** Skips validation, e.g. while the field is hidden. */
  skip?: (values: SettingsFormValues) => boolean;
};

/** Labelled number input with a $ / % / unit adornment and a hint. */
export function SettingsNumberField({
  name,
  label,
  helper,
  placeholder,
  prefix,
  suffix,
  integer = false,
  min = 0,
  max,
  skip,
}: SettingsNumberFieldProps) {
  const id = useId();
  const {
    register,
    formState: { errors },
  } = useFormContext<SettingsFormValues>();
  const error = errors[name];

  return (
    <div className="space-y-1.5">
      <label htmlFor={id} className="text-sm font-medium text-foreground">
        {label}
      </label>
      <div className="relative">
        {prefix && (
          <span
            className="pointer-events-none absolute top-1/2 left-3 -translate-y-1/2 text-sm text-muted-foreground"
            aria-hidden
          >
            {prefix}
          </span>
        )}
        <Input
          id={id}
          type="number"
          inputMode={integer ? "numeric" : "decimal"}
          step={integer ? 1 : "any"}
          min={min}
          max={max}
          placeholder={placeholder}
          aria-invalid={Boolean(error)}
          aria-describedby={`${id}-hint`}
          className={cn(prefix && "pl-7", suffix && "pr-16")}
          {...register(name, {
            validate: (value, values) => {
              if (skip?.(values)) return true;
              if (value.trim() === "") return "Required";
              const number = Number(value);
              if (!Number.isFinite(number)) return "Enter a number";
              if (integer && !Number.isInteger(number))
                return "Enter a whole number";
              if (number < min) return `Must be at least ${min}`;
              if (max !== undefined && number > max)
                return `Must be at most ${max}`;
              return true;
            },
          })}
        />
        {suffix && (
          <span
            className="pointer-events-none absolute top-1/2 right-3 -translate-y-1/2 text-xs text-muted-foreground"
            aria-hidden
          >
            {suffix}
          </span>
        )}
      </div>
      <p
        id={`${id}-hint`}
        className={cn(
          "text-xs",
          error ? "text-destructive" : "text-muted-foreground",
        )}
      >
        {error?.message ?? helper}
      </p>
    </div>
  );
}
