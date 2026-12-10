import { MONTHS } from "@/components/admin-verification/verification-filters";
import { Button } from "@/components/ui/button";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import type {
  T_admin_payment_type,
  T_admin_payments_query,
} from "@/types/admin";
import { FilterX } from "lucide-react";

const WEEKS = Array.from({ length: 53 }, (_, index) => index + 1);
const TRIGGER = "w-full bg-card data-[size=default]:h-10 sm:w-36";

type PaymentFiltersProps = {
  query: T_admin_payments_query;
  onChange: (change: {
    month?: number;
    week?: number;
    type?: T_admin_payment_type;
  }) => void;
  onReset: () => void;
  canReset: boolean;
};

/** Month, week and type pickers plus Reset. */
export function PaymentFilters({
  query,
  onChange,
  onReset,
  canReset,
}: PaymentFiltersProps) {
  return (
    <div className="grid grid-cols-2 gap-2 sm:flex sm:flex-wrap sm:items-center">
      <Select
        value={query.month ? String(query.month) : ""}
        onValueChange={(value) => onChange({ month: Number(value) })}
      >
        <SelectTrigger aria-label="Month" className={TRIGGER}>
          <SelectValue placeholder="Month" />
        </SelectTrigger>
        <SelectContent position="popper" className="max-h-72">
          {MONTHS.map((month, index) => (
            <SelectItem key={month} value={String(index + 1)}>
              {month}
            </SelectItem>
          ))}
        </SelectContent>
      </Select>

      <Select
        value={query.week ? String(query.week) : ""}
        onValueChange={(value) => onChange({ week: Number(value) })}
      >
        <SelectTrigger aria-label="Week" className={TRIGGER}>
          <SelectValue placeholder="Week" />
        </SelectTrigger>
        <SelectContent position="popper" className="max-h-72">
          {WEEKS.map((week) => (
            <SelectItem key={week} value={String(week)}>
              Week {week}
            </SelectItem>
          ))}
        </SelectContent>
      </Select>

      <Select
        value={query.type ?? ""}
        onValueChange={(value) =>
          onChange({ type: value as T_admin_payment_type })
        }
      >
        <SelectTrigger aria-label="Type" className={TRIGGER}>
          <SelectValue placeholder="Type" />
        </SelectTrigger>
        <SelectContent position="popper" align="end">
          <SelectItem value="payment">Payment</SelectItem>
          <SelectItem value="refund">Refund</SelectItem>
        </SelectContent>
      </Select>

      <Button
        type="button"
        variant="ghost"
        className="h-10 text-muted-foreground"
        onClick={onReset}
        disabled={!canReset}
      >
        <FilterX aria-hidden />
        Reset
      </Button>
    </div>
  );
}
