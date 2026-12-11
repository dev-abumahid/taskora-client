import { DecimalInput } from "./decimal-input";
import { OptionSelect } from "./option-select";
import { PERIOD_OPTIONS } from "./post-task-options";

type PeriodAmountRowProps = {
  id: string;
  label: string;
  period: string;
  onPeriodChange: (period: string) => void;
  amount: string;
  onAmountChange: (amount: string) => void;
  placeholder: string;
  invalid?: boolean;
};

/** Weekly / Fortnightly / Monthly next to an amount (Total Hours, Budget). */
export function PeriodAmountRow({
  id,
  label,
  period,
  onPeriodChange,
  amount,
  onAmountChange,
  placeholder,
  invalid = false,
}: PeriodAmountRowProps) {
  return (
    <div className="flex gap-3 sm:gap-4">
      <OptionSelect
        value={period}
        options={PERIOD_OPTIONS}
        onChange={onPeriodChange}
        ariaLabel={`${label} period`}
        className="w-32 shrink-0 sm:w-40"
      />
      <DecimalInput
        id={id}
        value={amount}
        onChange={onAmountChange}
        placeholder={placeholder}
        aria-invalid={invalid}
      />
    </div>
  );
}
