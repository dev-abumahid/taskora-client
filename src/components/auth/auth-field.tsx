import { Input } from "@/components/ui/input";
import type { ComponentProps, ReactNode } from "react";

type AuthFieldProps = ComponentProps<typeof Input> & {
  id: string;
  label: string;
  /** Shown on the right of the label, e.g. a show/hide toggle. */
  trailing?: ReactNode;
  error?: string;
};

/** Label + input + error message, for the auth forms. */
export function AuthField({
  id,
  label,
  trailing,
  error,
  ...inputProps
}: AuthFieldProps) {
  const errorId = `${id}-error`;
  return (
    <div className="space-y-1.5">
      <div className="flex items-center justify-between gap-2">
        <label htmlFor={id} className="text-sm font-medium text-foreground">
          {label}
        </label>
        {trailing}
      </div>
      <Input
        id={id}
        aria-invalid={Boolean(error)}
        aria-describedby={error ? errorId : undefined}
        className="h-11 rounded-xl px-4"
        {...inputProps}
      />
      {error && (
        <p id={errorId} className="text-xs text-destructive">
          {error}
        </p>
      )}
    </div>
  );
}
