import { Input } from "@/components/ui/input";
import { cn } from "cn";
import type { ComponentProps } from "react";
import { DECIMAL_PATTERN } from "./post-task-options";

type DecimalInputProps = Omit<ComponentProps<typeof Input>, "onChange"> & {
  value: string;
  onChange: (value: string) => void;
};

/** Text input that only accepts a number with up to two decimals. */
export function DecimalInput({
  value,
  onChange,
  className,
  ...props
}: DecimalInputProps) {
  return (
    <Input
      type="text"
      inputMode="decimal"
      value={value}
      onChange={(event) => {
        if (DECIMAL_PATTERN.test(event.target.value)) {
          onChange(event.target.value);
        }
      }}
      className={cn("h-12 bg-card px-3 dark:bg-card", className)}
      {...props}
    />
  );
}
