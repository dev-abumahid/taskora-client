import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { cn } from "cn";
import type { Option } from "./post-task-options";

type OptionSelectProps = {
  id?: string;
  value: string;
  options: Option[];
  onChange: (value: string) => void;
  ariaLabel?: string;
  className?: string;
};

/** Bordered dropdown the same height as the text inputs. */
export function OptionSelect({
  id,
  value,
  options,
  onChange,
  ariaLabel,
  className,
}: OptionSelectProps) {
  return (
    <Select value={value} onValueChange={onChange}>
      <SelectTrigger
        id={id}
        aria-label={ariaLabel}
        className={cn(
          "w-full bg-card px-3 data-[size=default]:h-12 dark:bg-card",
          className,
        )}
      >
        <SelectValue />
      </SelectTrigger>
      <SelectContent position="popper">
        {options.map((option) => (
          <SelectItem key={option.value} value={option.value}>
            {option.label}
          </SelectItem>
        ))}
      </SelectContent>
    </Select>
  );
}
