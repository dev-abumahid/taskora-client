import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { chartYears } from "./chart-scale";

type YearSelectProps = {
  value: number;
  onChange: (year: number) => void;
  label: string;
};

/** Picks the year a dashboard chart shows. */
export function YearSelect({ value, onChange, label }: YearSelectProps) {
  const years = chartYears();
  if (!years.includes(value)) years.push(value);

  return (
    <Select value={String(value)} onValueChange={(v) => onChange(Number(v))}>
      <SelectTrigger aria-label={label} size="sm" className="w-24">
        <SelectValue />
      </SelectTrigger>
      <SelectContent position="popper" align="end">
        {years.map((year) => (
          <SelectItem key={year} value={String(year)}>
            {year}
          </SelectItem>
        ))}
      </SelectContent>
    </Select>
  );
}
