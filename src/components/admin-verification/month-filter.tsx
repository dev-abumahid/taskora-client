import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { MONTHS } from "./verification-filters";

const ALL = "all";

type MonthFilterProps = {
  value?: number;
  onChange: (month: number | undefined) => void;
};

/** "All Months" or one month of the year. */
export function MonthFilter({ value, onChange }: MonthFilterProps) {
  return (
    <Select
      value={value ? String(value) : ALL}
      onValueChange={(next) =>
        onChange(next === ALL ? undefined : Number(next))
      }
    >
      <SelectTrigger
        aria-label="Submission month"
        className="w-full bg-card data-[size=default]:h-10 sm:w-44"
      >
        <SelectValue />
      </SelectTrigger>
      <SelectContent position="popper" align="end" className="max-h-72">
        <SelectItem value={ALL}>All Months</SelectItem>
        {MONTHS.map((month, index) => (
          <SelectItem key={month} value={String(index + 1)}>
            {month}
          </SelectItem>
        ))}
      </SelectContent>
    </Select>
  );
}
